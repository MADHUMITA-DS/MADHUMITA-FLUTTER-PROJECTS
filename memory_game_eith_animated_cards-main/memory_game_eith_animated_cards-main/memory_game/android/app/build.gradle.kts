plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // ✅ The Flutter Gradle Plugin must be applied after the Android and Kotlin plugins
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.memory_game"
    compileSdk = flutter.compileSdkVersion

    // ✅ Fix NDK mismatch
    ndkVersion = "27.0.12077973"

    defaultConfig {
        applicationId = "com.example.memory_game"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for release builds
            // Using debug keys so `flutter run --release` works for now
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}

flutter {
    source = "../.."
}
