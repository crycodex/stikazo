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
- Hay que revisar en Fase 3 el **ContentProvider** de Android que trae el plugin: authority, permisos y que no choque con el `applicationId` `com.crycode.stikazo`.
- Cómo detectamos que WhatsApp está instalado:
  - `url_launcher.canLaunchUrl('whatsapp://send')` en ambas plataformas.
  - En Android 11+ además hacen falta `<queries>` para `com.whatsapp` y `com.whatsapp.w4b` (ya en el manifest).
