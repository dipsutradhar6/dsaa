plugins {
    id("com.android.application")
    id("kotlin-android")

    // 🔹 Flutter Gradle Plugin (MUST be after Android/Kotlin)
    id("dev.flutter.flutter-gradle-plugin")

    // 🔥 Firebase Google Services Plugin
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.dsaa"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.dsaa"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion

        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // ⚠️ Debug signing only for development
            // For production, use proper keystore
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
