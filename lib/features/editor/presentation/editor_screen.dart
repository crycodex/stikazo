import 'dart:async';
import 'dart:io';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/failure_message.dart';
import 'package:stikazo/core/render/sticker_text_painter.dart';
import 'package:stikazo/features/audio/domain/audio_selection.dart';
import 'package:stikazo/features/audio/presentation/audio_panel.dart';
import 'package:stikazo/features/editor/domain/source_media.dart';
import 'package:stikazo/features/editor/domain/sticker_project.dart';
import 'package:stikazo/features/editor/domain/text_overlay.dart';
import 'package:stikazo/features/editor/domain/trim_window.dart';
import 'package:stikazo/features/editor/presentation/crop_viewport.dart';
import 'package:stikazo/features/editor/presentation/text_panel.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';
import 'package:video_player/video_player.dart';

/// Inicio de un sticker solo de texto: fondo ya generado.
class TextStickerSource {
  const new(this.media, {required this.backgroundArgb});

  final SourceMedia media;
  final int backgroundArgb;
}

/// Editor: encuadre, ventana de tiempo, texto y audio.
class EditorScreen extends StatefulWidget {
  const new({required this.media, super.key, this.textFirst = false});

  final SourceMedia media;

  /// Sticker de texto: el panel de texto va primero y con foco.
  final bool textFirst;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _cropKey = GlobalKey<CropViewportState>();
  VideoPlayerController? _video;
  Duration _desired = Mp4Spec.durations.first;
  Duration _start = Duration.zero;
  late AudioSelection _audio;
  TextOverlay _text = TextOverlay.none;
  bool _rendering = false;

  SourceMedia get _media => widget.media;

  TrimWindow get _trim => TrimWindow.fit(
    sourceDuration: _media.duration,
    desired: _desired,
    start: _start,
    loops: _media.kind == MediaKind.gif,
  );

  @override
  void initState() {
    super.initState();
    _audio = _media.hasAudio
        ? const AudioSelection(type: AudioSourceType.original)
        : AudioSelection.none;
    if (_media.kind == MediaKind.video) unawaited(_initVideo());
  }

  Future<void> _initVideo() async {
    final controller = VideoPlayerController.file(File(_media.path));
    await controller.initialize();
    await controller.setLooping(true);
    controller.addListener(_loopWindow);
    if (!mounted) {
      await controller.dispose();
      return;
    }
    setState(() => _video = controller);
    _syncVolume();
    await controller.play();
  }

  /// Mantiene la reproducción dentro de la ventana elegida.
  void _loopWindow() {
    final video = _video;
    if (video == null || !video.value.isInitialized) return;
    final pos = video.value.position;
    final trim = _trim;
    if (pos < trim.start || pos >= trim.end) {
      unawaited(video.seekTo(trim.start));
    }
  }

  void _syncVolume() {
    unawaited(
      _video?.setVolume(_audio.type == AudioSourceType.original ? 1 : 0),
    );
  }

  @override
  void dispose() {
    _video?.removeListener(_loopWindow);
    unawaited(_video?.dispose());
    super.dispose();
  }

  bool get _audioReady => switch (_audio.type) {
    AudioSourceType.file || AudioSourceType.mic => _audio.path != null,
    _ => true,
  };

  Future<void> _create() async {
    final crop = _cropKey.currentState?.currentCrop;
    if (crop == null) return;
    unawaited(_video?.pause());
    final router = GoRouter.of(context);
    String? overlayPath;
    if (!_text.isEmpty) {
      setState(() => _rendering = true);
      try {
        final tmp = await getTemporaryDirectory();
        overlayPath = p.join(
          tmp.path,
          'overlay_${DateTime.now().microsecondsSinceEpoch}.png',
        );
        await StickerTextPainter.renderPng(_text, path: overlayPath);
      } finally {
        if (mounted) setState(() => _rendering = false);
      }
    }
    final project = StickerProject(
      source: _media,
      crop: crop,
      trim: _trim,
      audio: _audio,
      overlayPath: overlayPath,
    );
    unawaited(router.push('/export', extra: project));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final trim = _trim;
    final sourceDuration = _media.duration;
    final maxStart = switch (_media.kind) {
      MediaKind.image => Duration.zero,
      MediaKind.gif => sourceDuration ?? Duration.zero,
      MediaKind.video =>
        sourceDuration == null ? Duration.zero : sourceDuration - trim.length,
    };
    final waitingVideo = _media.kind == MediaKind.video && _video == null;
    final textPanel = TextPanel(
      overlay: _text,
      autofocus: widget.textFirst,
      onChanged: (t) => setState(() => _text = t),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editorTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (waitingVideo)
            const AspectRatio(
              aspectRatio: 1,
              child: Center(child: CircularProgressIndicator()),
            )
          else
            CropViewport(
              key: _cropKey,
              media: _media,
              video: _video,
              foreground: _text.isEmpty
                  ? null
                  : CustomPaint(painter: StickerTextPainter(_text)),
            ),
          const SizedBox(height: 8),
          Text(
            l10n.editorFrameHint,
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          if (widget.textFirst) ...[const SizedBox(height: 16), textPanel],
          const SizedBox(height: 16),
          Text(l10n.editorDuration, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<Duration>(
            key: const Key('durationPicker'),
            showSelectedIcon: false,
            segments: [
              for (final d in Mp4Spec.durations)
                ButtonSegment(
                  value: d,
                  label: Text(l10n.editorSeconds(d.inSeconds)),
                ),
            ],
            selected: {_desired},
            onSelectionChanged: (v) => setState(() => _desired = v.first),
          ),
          if (maxStart > Duration.zero) ...[
            const SizedBox(height: 8),
            Text(l10n.editorStart(formatTime(trim.start))),
            Slider(
              key: const Key('startSlider'),
              max: maxStart.inMilliseconds.toDouble(),
              value: trim.start.inMilliseconds
                  .clamp(0, maxStart.inMilliseconds)
                  .toDouble(),
              onChanged: (v) {
                setState(() => _start = Duration(milliseconds: v.round()));
                unawaited(_video?.seekTo(_start));
              },
            ),
          ],
          if (!widget.textFirst) ...[const SizedBox(height: 16), textPanel],
          const SizedBox(height: 16),
          AudioPanel(
            selection: _audio,
            clipLength: trim.length,
            originalAvailable: _media.hasAudio,
            onChanged: (a) {
              setState(() => _audio = a);
              _syncVolume();
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: FilledButton.icon(
            key: const Key('createSticker'),
            onPressed: !waitingVideo && _audioReady && !_rendering
                ? _create
                : null,
            icon: const Icon(Icons.auto_awesome),
            label: Text(l10n.editorCreate),
          ),
        ),
      ),
    );
  }
}
