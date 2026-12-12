# ADR-002: Integración de packs de stickers con WhatsApp

- **Estado**: aceptado (Fase 0)
- **Fecha**: 2026-12-05
- **Decisión**: `whatsapp_stickers_injector` ^1.2.0 (MIT)

## Contexto

La vía oficial para terceros ([WhatsApp/stickers](https://github.com/WhatsApp/stickers)) **no acepta audio**. Stikazo la usa solo como **plan B**: un pack de stickers WebP animados *sin sonido*.

Los sound stickers (con audio) se crean únicamente desde el editor nativo de WhatsApp. Para eso Stikazo entrega un MP4 guardado en la galería y no usa ningún paquete de stickers.

Requisitos: Android **y** iOS, soporte de packs animados, mantenimiento activo y compatibilidad con Dart 3 y AGP 8.

## Opciones evaluadas (pub.dev y GitHub, 2026-12-05)

| Paquete | Versión / fecha | Plataformas | Animados | Estado |
|---|---|---|---|---|
| `whatsapp_stickers_handler` | 0.5.0 / 2025-04-20 | **Solo Android** | Sí (detecta) | Activo, pero no tiene iOS |
| `whatsapp_stickers_exporter` | 1.0.0 / 2023-02-03 | Android, iOS | — | **Abandonado** (SDK <3.0, previo a AGP 8) |
| `whatsapp_stickers_plus` | 1.1.1 / 2022-11-14 | Android, iOS | — | **Abandonado** |
| **`whatsapp_stickers_injector`** | **1.2.0 / 2026-11-02** | **Android, iOS** | **Sí** (`animatedStickerPack`, o lo detecta solo) | Activo; Swift Package Manager y CocoaPods; Kotlin |

Ninguno de los tres paquetes del brief cumple Android + iOS + mantenimiento. El injector apareció buscando en pub.dev.

## Decisión

Usar **`whatsapp_stickers_injector`**.

## Reglas de WhatsApp que respetamos

Están en `export_specs.dart`. Fuentes: el README del injector y la API oficial.

- Sticker 512×512 WebP.
  - Estático: ≤ 100 KB.
  - Animado: ≤ 500 KB, **cada frame ≥ 8 ms**, duración ≤ 10 s.
- Pack de 3 a 30 stickers, **sin mezclar** estáticos y animados.
- Ícono de bandeja: PNG 96×96 (estático, también en packs animados).
- Android: `noCompress += "webp"` en `build.gradle.kts`, para que AAPT no recomprima los WebP.
- iOS: iOS 13 o superior (el proyecto ya está en 15 por FFmpeg). Necesita `LSApplicationQueriesSchemes` con `whatsapp`.

## Consecuencias y riesgos

- **Mantenedor único** con poca adopción (~850 descargas en 30 días). Mitigación: encapsular el paquete detrás de una interfaz `StickerPackExporter` en `features/export/data`, para poder cambiarlo o hacer un fork sin tocar el dominio.
- **Hallazgo en Fase 0 (manifest del plugin 1.2.0):**
  - Declara `android:name="io.flutter.app.FlutterApplication"`, una clase del embedding v1 que ya no existe. El merge fallaba. Lo resolvimos con `tools:replace="android:name"` en nuestro `<application>`, así que gana `${applicationName}`.
  - También fuerza `android:allowBackup="false"`. Para el MVP lo aceptamos, porque las creaciones son locales y regenerables.
  - Registra `.StickerContentProvider` con authority `${applicationId}.stickercontentprovider` y `readPermission="com.whatsapp.sticker.READ"`. Con nuestro ID queda `com.crycode.stikazo.stickercontentprovider`.
  - Conviene reportar el `FlutterApplication` al mantenedor.
- Hay que revisar en Fase 3 el **ContentProvider** de Android que trae el plugin: authority, permisos y que no choque con el `applicationId` `com.crycode.stikazo`.
- Cómo detectamos que WhatsApp está instalado:
  - `url_launcher.canLaunchUrl('whatsapp://send')` en ambas plataformas.
  - En Android 11+ además hacen falta `<queries>` para `com.whatsapp` y `com.whatsapp.w4b` (ya en el manifest).

## Actualización 2026-12-12: sonidos en packs de terceros (API oficial)

Desde el **2026-12-10** WhatsApp acepta un sonido opcional por sticker en packs de terceros ([WhatsApp/stickers#1163](https://github.com/WhatsApp/stickers/issues/1163), commit `834353f`, [wiki Sticker Sounds](https://github.com/WhatsApp/stickers/wiki/Sticker-Sounds)).

- **Versiones mínimas:** WhatsApp Android 2.26.48.10+ e iOS 2.26.48.23+. Las versiones anteriores agregan el pack sin sonido.
- **Formato:** `.opus` (Ogg Opus, recomendado) o `.m4a` sin edit list; ≤ 10 s; ≤ 1 MB (se recomiendan ≤ 100 KB); mono y con volumen normalizado.
- **Rechazo total:** si un sonido no cumple, WhatsApp rechaza el pack entero.
- **iOS:** campo `sound_data` (base64) en cada sticker del JSON que va al portapapeles.
- **Android:** columna `sticker_sound_file_name` en el ContentProvider; el archivo se entrega por `stickers_asset/{id}/{nombre}`. El nombre no puede pasar de 128 caracteres.

**Decisión:** `whatsapp_stickers_injector` 1.2.0 no lo soporta todavía, así que lo copiamos en `packages/whatsapp_stickers_injector` (MIT) y le agregamos sonido: `addSticker(..., sound:)` en Dart, `sound_data` en iOS, y la columna más la entrega del archivo en Android. En Android cada sonido se expone con un alias corto (`sound_N.opus`), porque el plugin usa la ruta completa del archivo como nombre y superaría los 128 caracteres. Stikazo genera `sticker.opus` (mono, 48 kHz, 32 kbps, `loudnorm`, ≤ 9,9 s y sin metadatos).

**Cuándo volver al paquete de pub.dev:** cuando publiquen una versión con sonidos. En ese momento se borra `packages/` y se cambia la dependencia.
