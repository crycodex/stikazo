import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firma de release: android/key.properties (fuera de git). Ver README.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
val hasReleaseKey = keystoreProperties.getProperty("storeFile") != null

android {
    namespace = "com.crycode.stikazo"
    // compileSdk 37: el más reciente instalado; no afecta a targetSdk.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.crycode.stikazo"
        // FFmpegKit (ffmpeg_kit_flutter_new_full) exige API 24. Ver docs/ADR-001-ffmpeg.md.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Lint de release se cae dentro de image_picker_android (NoSuchMethodError
    // en JavaDocParser, bug de AGP 9.3 + lint). `flutter analyze` y las pruebas
    // siguen cubriendo el código de la app. Volver a activarlo al actualizar AGP.
    lint {
        checkReleaseBuilds = false
    }

    // WhatsApp necesita los .webp sin recomprimir. Ver docs/ADR-002-whatsapp.md.
    androidResources {
        noCompress += "webp"
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Sin key.properties firma con la clave de debug: sirve para
            // `flutter run --release`, pero Google Play rechaza ese bundle.
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}
