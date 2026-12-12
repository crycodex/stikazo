import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/features/settings/data/developer_apps_repository.dart';

void main() {
  test('App Store: apps del lookup real, sin el artista ni parámetros', () {
    final apps = DeveloperAppsRepository.parseAppStore(
      File('test/fixtures/stores/appstore_lookup.json').readAsStringSync(),
    );
    expect(apps.map((a) => a.name), [
      'Scope it',
      'Chulla Cash',
      'SwapMe',
      'Tribbe',
      'nidus',
    ]);
    expect(
      apps.first.storeUrl,
      'https://apps.apple.com/ng/app/scope-it/id6760556574',
    );
    expect(apps.every((a) => a.iconUrl!.startsWith('https://')), isTrue);
  });

  test('App Store: respuesta inesperada → lista vacía', () {
    expect(DeveloperAppsRepository.parseAppStore('[]'), isEmpty);
    expect(DeveloperAppsRepository.parseAppStore('{"results": 3}'), isEmpty);
  });

  test('Google Play: nombre, ficha e icono grande desde el HTML real', () {
    final apps = DeveloperAppsRepository.parsePlay(
      File('test/fixtures/stores/play_developer.html').readAsStringSync(),
    );
    expect(apps, hasLength(7));
    final scope = apps.firstWhere((a) => a.id == 'com.crycode.scopeit');
    expect(scope.name, 'Scope it');
    expect(
      scope.storeUrl,
      'https://play.google.com/store/apps/details?id=com.crycode.scopeit',
    );
    expect(scope.iconUrl, endsWith('=s192'));
    expect(apps.map((a) => a.name), isNot(contains('cry.code')));
  });

  test('Google Play: no lista Stikazo ni repite apps', () {
    const html = '''
<a href="/store/apps/details?id=com.crycode.stikazo"><span>Stikazo</span></a>
<a href="/store/apps/details?id=com.x.y"><span>X &amp; Y</span></a>
<a href="/store/apps/details?id=com.x.y"><span>X &amp; Y</span></a>
''';
    final apps = DeveloperAppsRepository.parsePlay(html);
    expect(apps.single.name, 'X & Y');
    expect(apps.single.iconUrl, isNull);
  });
}
