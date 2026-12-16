plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.roommatefinder.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.roommatefinder.app"
        minSdk = 21
        targetSdk = 34
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Create your keystore file and fill in the details below.
            // Run this command to generate a keystore:
            // keytool -genkey -v -keystore ~/roommate-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias roommate
            //
            // signingConfigs {
            //     create("release") {
            //         storeFile = file("PATH_TO_YOUR_KEYSTORE.jks")
            //         storePassword = "YOUR_STORE_PASSWORD"
            //         keyAlias = "roommate"
            //         keyPassword = "YOUR_KEY_PASSWORD"
            //     }
            // }
            // signingConfig = signingConfigs.getByName("release")
            signingConfig = signingConfigs.getByName("debug") // Replace with release signing before upload
        }
    }
}

flutter {
    source = "../.."
}
