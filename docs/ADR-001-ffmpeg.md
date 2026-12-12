# ADR-001: Procesamiento de medios con FFmpeg

- **Estado**: aceptado (Fase 0)
- **Fecha**: 2026-12-05
- **Decisión**: `ffmpeg_kit_flutter_new_full` ^3.0.0 (LGPL-3.0)

## Contexto

Stikazo procesa todo en el dispositivo: recorte 1:1, recorte temporal de 5/10 s, mezcla de audio con desfase, exportación a MP4 (H.264 + AAC) y a WebP animado. Hace falta FFmpeg en Android e iOS.

- El FFmpegKit original (`arthenica/ffmpeg-kit`) está retirado y sus paquetes de pub.dev están marcados como *discontinued* (p. ej. `ffmpeg_kit_flutter_min` 6.0.3).
- La app será de código cerrado, así que no se pueden usar codificadores GPL (x264, x265, xvidcore, vid.stab).
- Necesitamos: H.264 por hardware (MediaCodec en Android, VideoToolbox en iOS), el AAC nativo de FFmpeg y `libwebp` para WebP animado.

## Opciones evaluadas (verificado en pub.dev y GitHub el 2026-12-05)

Fork `sk3llo/ffmpeg_kit_flutter`: FFmpeg 9.1, publicado el 2026-11-20, 9 variantes con la misma API de Dart. Pide Flutter ≥ 3.41 y Dart ^3.11.

> **Corrección (2026-12-05, iPhone real):** el README del fork dice FFmpeg 9.1, pero el binario de iOS que se carga con `_full` 3.0.0 es FFmpeg **8.0**. El log muestra `ffmpeg-kit-flutter-ios-custom-arm64-8.0.0` y librerías `Lavc62`/`Lavf62`. Los comandos de la app funcionan igual en 8.0 (MP4, WebP y PNG verificados en el teléfono). Las pruebas de escritorio usan el FFmpeg 9 de Homebrew, así que una opción nueva de la 9 podría pasar en el Mac y fallar en el teléfono: hay que evitar opciones exclusivas de 9.x.

| Variante | Licencia | libwebp | VideoToolbox iOS | MediaCodec Android | ¿Sirve? |
|---|---|---|---|---|---|
| `_min` 4.0.0 | LGPL | ❌ | ✅ | ✅ | Sin WebP |
| `_video` 3.0.0 | LGPL | ✅ | ❌ | ✅ | **Sin H.264 en iOS** |
| `_audio` / `_https` | LGPL | ❌ | ❌ | ✅ | No |
| `_full` 3.0.0 | LGPL | ✅ | ✅ | ✅ | **Sí** |
| `ffmpeg_kit_flutter_new` 5.0.0 | **GPL** (full-gpl) | ✅ | ✅ | ✅ | No: incluye x264 |
| `_min_gpl`, `_https_gpl`, `_converter_gpl` | GPL | — | — | — | No |

> Ojo: el paquete **sin sufijo** (`ffmpeg_kit_flutter_new`) es la variante *full-gpl*, aunque pub.dev lo etiquete como LGPL. No usarlo.

Alternativa: `ffmpeg_kit_extended_flutter` 1.0.3 (FFmpeg 9.0.3, 2026-12-03, pide Flutter ≥ 3.47). Es más nuevo y tiene poca adopción (~2,3k descargas en 30 días frente a ~70k del fork de sk3llo). Lo descartamos por ahora.

## Decisión

Usar **`ffmpeg_kit_flutter_new_full`**: es la única variante LGPL que trae a la vez libwebp, VideoToolbox y MediaCodec.

Codificadores:

- **MP4 en Android**: `h264_mediacodec`
- **MP4 en iOS**: `h264_videotoolbox`
- **Audio**: `aac` (nativo de FFmpeg, LGPL)
- **WebP animado**: `libwebp_anim`; **WebP estático**: `libwebp`
- **Sin respaldo por software** (decidido el 2026-12-12, antes de publicar): `libopenh264` viene en `_full`, pero no se usa. Si el codificador por hardware falla, el sticker se guarda sin MP4 (`Creation.hasMp4 = false`). Sigue sirviendo para el pack de WhatsApp (WebP + Opus); lo único que no se puede es guardarlo ni compartirlo como video.

Los nombres de los codificadores están en `lib/core/config/export_specs.dart`.

Mínimos de plataforma que impone el fork: **Android API 24** e **iOS 15.0**.

Ejecución: siempre con `FFmpegKit.executeAsync`, que corre fuera del hilo de UI. El progreso sale de `StatisticsCallback` (tiempo procesado / duración) y para cancelar se usa `FFmpegKit.cancel(sessionId)`.

## Consecuencias y riesgos

1. **Tamaño del binario**: `_full` agrega bibliotecas que no usamos (tesseract, srt, libass…).
   - Mitigación inmediata: publicar App Bundle en Android (split por ABI).
   - Mitigación futura: compilar nuestro propio ffmpeg-kit LGPL solo con libwebp, MediaCodec y VideoToolbox. El tamaño real se mide en la verificación de Fase 0/1.
2. **`h264_mediacodec` varía según el fabricante** (formatos de píxel, perfiles, bitrate mínimo).
   - En Fase 1 se prueba en al menos 2 dispositivos Android.
   - Si falla, el sticker queda sin MP4 (ver arriba).
3. **Patentes de H.264 con `libopenh264`**: Cisco solo cubre las regalías de *sus* binarios descargados en tiempo de ejecución, no de un binario compilado dentro de la app. Usar el fallback compilado puede exponer a licencias de MPEG LA/Via LA. Los codificadores por hardware no tienen este problema porque la licencia la cubre el fabricante o el SO. **Decidido:** no se usa el respaldo, y los codificadores por hardware evitan el problema.
4. **Obligaciones LGPL-3.0**:
   - Enlace dinámico (el fork lo hace: `.so` en Android y `.xcframework` dinámicos en iOS).
   - Pantalla de licencias en la app (`showLicensePage` + avisos de FFmpeg).
   - Indicar dónde obtener el código fuente de FFmpeg y del fork.
   - No impedir que se reemplace la biblioteca.
5. **Cambios de FFmpeg 9**: algunas opciones antiguas ya no existen y fallan con "Unrecognized option". Los builders de comandos de Fase 1 se prueban contra 9.1.
6. **iOS**: el fork se integra con Swift Package Manager (XCFrameworks con checksum fijado) o con CocoaPods (zip con SHA-256 fijado que se descarga de GitHub la primera vez).
