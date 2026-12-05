import 'dart:async';

import 'package:ffmpeg_kit_flutter_new_full/ffmpeg_kit_config.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/app_failure.dart';
import 'package:stikazo/core/errors/failure_message.dart';
import 'package:stikazo/features/audio/domain/audio_selection.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Elección de audio: original / archivo / micrófono / ninguno, fragmento y
/// desfase de sincronía.
class AudioPanel extends ConsumerStatefulWidget {
  const new({
    required this.selection,
    required this.clipLength,
    required this.originalAvailable,
    required this.onChanged,
    super.key,
  });

  final AudioSelection selection;
  final Duration clipLength;
  final bool originalAvailable;
  final ValueChanged<AudioSelection> onChanged;

  @override
  ConsumerState<AudioPanel> createState() => _AudioPanelState();
}

class _AudioPanelState extends ConsumerState<AudioPanel> {
  final _recorder = AudioRecorder();
  Timer? _timer;
  int _recordedSeconds = 0;
  bool _recording = false;

  /// Duración del archivo/grabación elegido (para el slider de inicio).
  Duration? _audioDuration;

  AudioSelection get _s => widget.selection;

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_recorder.dispose());
    super.dispose();
  }

  void _showError(Object error) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(failureMessage(l10n, error))));
  }

  Future<void> _useAudio(AudioSourceType type, String path) async {
    final duration = await ref.read(mediaProbeProvider).audioDuration(path);
    setState(() => _audioDuration = duration);
    widget.onChanged(AudioSelection(type: type, path: path, offset: _s.offset));
  }

  Future<void> _pickFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: InputSpec.audioExtensions,
      );
      if (files.isEmpty) return;
      final file = files.first;
      // En Android puede llegar un content:// sin ruta: FFmpeg lo lee por SAF.
      final path =
          file.path ??
          await FFmpegKitConfig.getSafParameterForRead(file.uri.toString());
      if (path == null) throw UnsupportedCodecFailure(file.name);
      await _useAudio(AudioSourceType.file, path);
    } on Object catch (e) {
      _showError(e);
    }
  }

  Future<void> _startRecording() async {
    try {
      if (!await _recorder.hasPermission()) {
        throw const PermissionDeniedFailure('microphone');
      }
      final dir = await getTemporaryDirectory();
      final path = p.join(
        dir.path,
        'mic_${DateTime.now().millisecondsSinceEpoch}.m4a',
      );
      await _recorder.start(const RecordConfig(numChannels: 1), path: path);
      setState(() {
        _recording = true;
        _recordedSeconds = 0;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        setState(() => _recordedSeconds++);
        if (_recordedSeconds >= InputSpec.maxMicRecording.inSeconds) {
          unawaited(_stopRecording());
        }
      });
    } on Object catch (e) {
      _showError(e);
    }
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();
    final path = await _recorder.stop();
    setState(() => _recording = false);
    if (path == null) return;
    try {
      await _useAudio(AudioSourceType.mic, path);
    } on Object catch (e) {
      _showError(e);
    }
  }

  void _selectType(AudioSourceType type) {
    if (_recording) return;
    setState(() => _audioDuration = null);
    widget.onChanged(AudioSelection(type: type, offset: _s.offset));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final types = [
      if (widget.originalAvailable) AudioSourceType.original,
      AudioSourceType.file,
      AudioSourceType.mic,
      AudioSourceType.none,
    ];
    String label(AudioSourceType t) => switch (t) {
      AudioSourceType.original => l10n.audioOriginal,
      AudioSourceType.file => l10n.audioFile,
      AudioSourceType.mic => l10n.audioMic,
      AudioSourceType.none => l10n.audioNone,
    };

    final maxStart = _audioDuration == null
        ? Duration.zero
        : _audioDuration! - widget.clipLength;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.editorAudio, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<AudioSourceType>(
          key: const Key('audioType'),
          showSelectedIcon: false,
          segments: [
            for (final t in types)
              ButtonSegment(value: t, label: Text(label(t))),
          ],
          selected: {_s.type},
          onSelectionChanged: (v) => _selectType(v.first),
        ),
        const SizedBox(height: 8),
        if (_s.type == AudioSourceType.file)
          OutlinedButton.icon(
            onPressed: _pickFile,
            icon: const Icon(Icons.library_music_outlined),
            label: Text(
              _s.path == null ? l10n.audioPickFile : p.basename(_s.path!),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (_s.type == AudioSourceType.mic && _recording)
          FilledButton.icon(
            onPressed: _stopRecording,
            icon: const Icon(Icons.stop),
            label: Text(
              l10n.audioRecording(
                _recordedSeconds,
                InputSpec.maxMicRecording.inSeconds,
              ),
            ),
          )
        else if (_s.type == AudioSourceType.mic)
          OutlinedButton.icon(
            onPressed: _startRecording,
            icon: const Icon(Icons.mic),
            label: Text(
              _s.path == null ? l10n.audioRecord : l10n.audioReRecord,
            ),
          ),
        if (_s.path != null && maxStart > Duration.zero) ...[
          const SizedBox(height: 8),
          Text(l10n.audioFragmentStart(formatTime(_s.start))),
          Slider(
            max: maxStart.inMilliseconds.toDouble(),
            value: _s.start.inMilliseconds
                .clamp(0, maxStart.inMilliseconds)
                .toDouble(),
            onChanged: (v) => widget.onChanged(
              _s.copyWith(start: Duration(milliseconds: v.round())),
            ),
          ),
        ],
        if (_s.hasAudio) ...[
          const SizedBox(height: 8),
          Text(l10n.audioOffset(_s.offset.inMilliseconds)),
          Slider(
            key: const Key('offsetSlider'),
            min: -InputSpec.maxSyncOffset.inMilliseconds.toDouble(),
            max: InputSpec.maxSyncOffset.inMilliseconds.toDouble(),
            divisions: 40,
            value: _s.offset.inMilliseconds.toDouble(),
            label: '${_s.offset.inMilliseconds} ms',
            onChanged: (v) => widget.onChanged(
              _s.copyWith(offset: Duration(milliseconds: v.round())),
            ),
          ),
          Text(l10n.audioOffsetHint, style: theme.textTheme.bodySmall),
        ],
      ],
    );
  }
}
