import 'package:flutter/foundation.dart';

/// Avisos que exige la LGPL-3.0 de FFmpeg (ver docs/ADR-001-ffmpeg.md).
///
/// El texto completo de la licencia del plugin ya lo agrega Flutter desde su
/// archivo LICENSE; aquí se indica qué se usa y dónde está el código fuente.
void registerExtraLicenses() {
  LicenseRegistry.addLicense(
    () => Stream.value(
      const LicenseEntryWithLineBreaks(
        ['FFmpeg', 'ffmpeg_kit_flutter_new_full'],
        '''
Stikazo usa FFmpeg (https://ffmpeg.org) a través de ffmpeg_kit_flutter_new_full, con licencia GNU LGPL versión 3.

FFmpeg se enlaza de forma dinámica (bibliotecas .so en Android y XCFrameworks dinámicos en iOS) y no se modificó.

Código fuente:
- FFmpeg: https://ffmpeg.org/download.html
- ffmpeg_kit_flutter_new_full: https://github.com/sk3llo/ffmpeg_kit_flutter

Texto de la licencia: https://www.gnu.org/licenses/lgpl-3.0.html''',
      ),
    ),
  );
}
