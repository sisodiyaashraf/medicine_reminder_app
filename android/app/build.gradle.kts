plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.medicine_reminder_app"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        // FIX 1: Use simple string "17" to avoid deprecation warnings
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.example.medicine_reminder_app"
        // Recommended minSdk for local_notifications
        minSdk = flutter.minSdkVersion
        targetSdk = 36

        // FIX 2: Use .toInt() for Kotlin (Groovy uses .toInteger())
        versionCode = flutter.versionCode.toInt()
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
