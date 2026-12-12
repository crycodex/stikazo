# Stikazo

Stikazo crea stickers con sonido para WhatsApp, y todo el procesamiento ocurre en el dispositivo.

La app no inyecta audio en WhatsApp. Lo que hace es:

1. Produce un MP4 cuadrado (512×512, H.264 + AAC, de 5 o 10 s) listo para el editor nativo de *sound stickers* de WhatsApp.
2. Como plan B, genera un pack de stickers WebP animados **sin sonido** usando la API oficial para terceros.

## Requisitos

- Flutter **3.50.2** (stable) / Dart 3.14
- Android: minSdk 24, compileSdk 37, targetSdk 36, Gradle 9.5, AGP 9.3.1, Kotlin 2.4.20
- iOS: 15.0 o superior (Swift Package Manager)

## Comandos

```bash
flutter pub get
dart run build_runner build -d        # cuando haya código generado (Riverpod/Drift/Freezed)
flutter analyze
flutter test
flutter run
```

## Estructura

```
lib/
  app/        App, router (go_router, 3 pestañas), tema verde/negro/blanco y logo
  core/       config/export_specs.dart (límites de exportación), errors, ffmpeg, permissions, storage, platform
  features/   create · editor · audio · export · library · packs · settings · onboarding
assets/brand/ logo (SVG maestros, icono de app, splash)
  l10n/       app_es.arb (plantilla) y app_en.arb
docs/         ADRs
```

## Decisiones

- [ADR-001 · FFmpeg](docs/ADR-001-ffmpeg.md): `ffmpeg_kit_flutter_new_full` (LGPL), con H.264 por hardware y libwebp.
- [ADR-002 · WhatsApp](docs/ADR-002-whatsapp.md): `whatsapp_stickers_injector`.
- [ADR-003 · Persistencia](docs/ADR-003-persistencia.md): Drift.

## Estado

- **Fase 0**: base, dependencias y ADRs.
- **Fase 1** (pipeline + UI básica):
  - Flujo: galería/cámara → editor (encuadre 1:1, 5/10 s, inicio, audio original/archivo/micrófono/ninguno, sincronía ±1 s) → exportación con progreso y cancelar → MP4 + WebP + bandeja.
  - Desde el sticker: guardar en galería, compartir, abrir WhatsApp y pack WebP sin sonido.
  - «Mis creaciones» guarda carpetas en documentos; Drift llega en Fase 4.

Pruebas: `flutter test`. Las que corren FFmpeg real (`test/core/ffmpeg/ffmpeg_desktop_test.dart`, etiqueta `ffmpeg`) usan el `ffmpeg` de macOS y se saltan si no está instalado. Los fixtures de `test/fixtures` son sintéticos (lavfi).

- **Fase 2** (app completa):
  - Logo «sticker sonoro» (sticker redondo que se despega con un ecualizador). Iconos: `dart run flutter_launcher_icons`; splash: `dart run flutter_native_splash:create`. Fuentes en `assets/brand/`.
  - Tema tipo WhatsApp (`AppColors` en `lib/app/theme.dart`) con modo claro, oscuro y automático.
  - Pestañas: Stickers (colección con filtros y selección múltiple para borrar, compartir o agregar a un pack) · Packs · Ajustes.
  - Packs con nombre en `packs.json`: los stickers nuevos van solos al pack más reciente de su tipo. Quien venía de la Fase 1 recibe sus packs automáticos ya migrados.
  - Texto encima de cualquier sticker: un PNG transparente hecho con `StickerTextPainter` que FFmpeg superpone con `overlay`. También hay stickers solo de texto y fotos con la cámara.
  - Introducción la primera vez. Las preferencias se guardan en `settings.json`.

## Publicar

### Android (Google Play)

1. Crea la clave de subida **una sola vez** y guárdala fuera del repositorio, con copia de seguridad (si se pierde, no puedes actualizar la app):
   ```bash
   mkdir -p ~/keys && chmod 700 ~/keys
   keytool -genkey -v -keystore ~/keys/stikazo-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Crea `android/key.properties` (ya está en `.gitignore`):
   ```properties
   storeFile=/Users/<tú>/keys/stikazo-upload.jks
   storePassword=…
   keyAlias=upload
   keyPassword=…
   ```
3. `flutter build appbundle --release` y sube `build/app/outputs/bundle/release/app-release.aab`.
   Sin `key.properties`, el bundle sale firmado con la clave de debug y Google Play lo rechaza.

Lint de release está apagado por un fallo de AGP dentro de `image_picker_android` (ver `android/app/build.gradle.kts`).

### iOS (App Store)

`flutter build ipa` (equipo `TMQGHGW295`) y súbelo con Transporter o Xcode › Organizer.
Ya están listos `ITSAppUsesNonExemptEncryption = false` y `PrivacyInfo.xcprivacy` (sin rastreo ni datos recopilados). La app funciona en iPhone (solo vertical) y en iPad (todas las orientaciones).

### Privacidad (fichas de las tiendas)

- No se recopilan datos: los stickers se crean y se guardan en el teléfono.
- La red solo se usa en Ajustes › «Más del desarrollador», que lee la lista pública de apps del App Store o de Google Play.
- Permisos: cámara y micrófono (para crear el sticker) y guardar en la galería. En Android no se piden permisos de galería, porque se usa el selector del sistema.
- Las dos tiendas piden una URL de política de privacidad: hay un borrador en `docs/PRIVACY.md`.

