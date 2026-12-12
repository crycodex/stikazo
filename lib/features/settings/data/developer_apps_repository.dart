import 'dart:convert';
import 'dart:io';

import 'package:stikazo/features/settings/domain/developer_app.dart';

/// Descarga la lista de apps del desarrollador desde la tienda.
///
/// - App Store: API pública de búsqueda de iTunes (JSON).
/// - Google Play: no tiene API pública; se lee el HTML de la página de
///   desarrollador. Si Google cambia el HTML, la lista sale vacía y la UI
///   muestra solo el botón a la tienda.
class DeveloperAppsRepository {
  const new({this.timeout = const Duration(seconds: 10)});

  final Duration timeout;

  Future<List<DeveloperApp>> fetch({
    required bool iOS,
    required String languageCode,
    required String countryCode,
  }) async {
    if (iOS) {
      final country = countryCode.toLowerCase();
      var apps = parseAppStore(await _get(_lookup(country)));
      // La API filtra por tienda: si en tu país no hay ninguna, se usa la
      // tienda donde están publicadas.
      if (apps.isEmpty && country != 'ng') {
        apps = parseAppStore(await _get(_lookup('ng')));
      }
      return apps;
    }
    final uri = DeveloperLinks.playPage.replace(
      queryParameters: {
        'id': DeveloperLinks.playDeveloperId,
        'hl': languageCode,
        'gl': countryCode,
      },
    );
    return parsePlay(await _get(uri));
  }

  static Uri _lookup(String country) =>
      Uri.https('itunes.apple.com', '/lookup', {
        'id': DeveloperLinks.appStoreArtistId,
        'entity': 'software',
        'country': country,
      });

  Future<String> _get(Uri uri) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(uri).timeout(timeout);
      // Sin esto, Google Play responde una versión sin la lista de apps.
      request.headers.set(HttpHeaders.userAgentHeader, 'Mozilla/5.0');
      final response = await request.close().timeout(timeout);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}', uri: uri);
      }
      return await response.transform(utf8.decoder).join().timeout(timeout);
    } finally {
      client.close(force: true);
    }
  }

  static bool _isSelf(String id, String name) =>
      DeveloperLinks.selfIds.contains(id) ||
      name.trim().toLowerCase() == DeveloperLinks.selfName;

  /// Apps de la respuesta de `itunes.apple.com/lookup`.
  static List<DeveloperApp> parseAppStore(String body) {
    final json = jsonDecode(body);
    if (json is! Map<String, Object?>) return const [];
    final results = json['results'];
    if (results is! List<Object?>) return const [];
    return [
      for (final r in results)
        if (r is Map<String, Object?> &&
            r['wrapperType'] == 'software' &&
            r['trackName'] is String &&
            r['trackViewUrl'] is String &&
            !_isSelf('${r['bundleId']}', r['trackName']! as String))
          DeveloperApp(
            id: '${r['trackId']}',
            name: r['trackName']! as String,
            storeUrl: (r['trackViewUrl']! as String).split('?').first,
            iconUrl: (r['artworkUrl512'] ?? r['artworkUrl100']) as String?,
          ),
    ];
  }

  static final _anchor = RegExp(
    r'<a[^>]*href="/store/apps/details\?id=([\w.]+)[^"]*"[^>]*>(.*?)</a>',
    dotAll: true,
  );
  static final _icon = RegExp(
    r'<img[^>]*?(?:src|srcset)="(https://play-lh\.googleusercontent\.com/[^" ]+=s\d+)',
  );
  static final _text = RegExp('>([^<>]+)<');

  /// Apps de la página de desarrollador de Google Play.
  static List<DeveloperApp> parsePlay(String html) {
    final seen = <String>{};
    final apps = <DeveloperApp>[];
    for (final m in _anchor.allMatches(html)) {
      final id = m.group(1)!;
      final inner = m.group(2)!;
      final name = _text
          .allMatches(inner)
          .map((t) => _unescape(t.group(1)!.trim()))
          .where((t) => t.isNotEmpty && t != DeveloperLinks.playDeveloperId)
          .firstOrNull;
      if (name == null || _isSelf(id, name) || !seen.add(id)) continue;
      final icon = _icon.firstMatch(inner)?.group(1);
      apps.add(
        DeveloperApp(
          id: id,
          name: name,
          storeUrl: 'https://play.google.com/store/apps/details?id=$id',
          // s64 es muy chico para pantallas de alta densidad.
          iconUrl: icon?.replaceFirst(RegExp(r'=s\d+$'), '=s192'),
        ),
      );
    }
    return apps;
  }

  static String _unescape(String s) => s
      .replaceAll('&amp;', '&')
      .replaceAll('&#39;', "'")
      .replaceAll('&quot;', '"')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');
}
