import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keyPropertiesFile = rootProject.file("key.properties")
val keyProperties = Properties().apply {
    if (keyPropertiesFile.exists()) load(FileInputStream(keyPropertiesFile))
}

// Opt-in bypass for the release-signing guard below, for builders that sign
// (or verify) the APK themselves, such as F-Droid's build server (issue #112).
// Set CITTA_ALLOW_UNSIGNED=1 in the environment, or pass the Gradle property
// -PallowUnsignedRelease (bare, =true or =1; also settable through
// ORG_GRADLE_PROJECT_allowUnsignedRelease). Only explicit true values count,
// so CITTA_ALLOW_UNSIGNED=0 or -PallowUnsignedRelease=false keep the guard.
// Never set it in gradle.properties: that would disable the guard for good.
fun isTruthy(value: Any?): Boolean =
    value?.toString()?.trim()?.lowercase() in setOf("1", "true")

val allowUnsignedRelease =
    project.findProperty("allowUnsignedRelease")
        ?.let { it.toString().isEmpty() || isTruthy(it) } == true ||
        isTruthy(System.getenv("CITTA_ALLOW_UNSIGNED"))

android {
    namespace = "com.hkadekar.citta"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    // Keep AGP's dependency-metadata blob (encrypted with a Google key) out of
    // the APK signing block and the AAB. F-Droid flags it as non-free (issue #108).
    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    signingConfigs {
        if (keyPropertiesFile.exists()) {
            create("release") {
                keyAlias = keyProperties["keyAlias"] as String
                keyPassword = keyProperties["keyPassword"] as String
                storeFile = file(keyProperties["storeFile"] as String)
                storePassword = keyProperties["storePassword"] as String
            }
        }
    }

    defaultConfig {
        applicationId = "com.hkadekar.citta"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = if (keyPropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                null
            }
        }
    }
}

// Fail loudly when a release artifact is requested without signing config,
// unless the unsigned-release bypass above is set.
// Use debug builds (flutter build apk --debug) for local dev without a keystore.
tasks.configureEach {
    if ((name.startsWith("assemble") || name.startsWith("bundle")) && name.contains("Release")) {
        doFirst {
            if (!keyPropertiesFile.exists() && !allowUnsignedRelease) {
                throw GradleException(
                    "\nRelease signing requires android/key.properties.\n" +
                    "See android/key.properties.example for setup instructions.\n" +
                    "Use 'flutter build apk --debug' for local development without a release keystore.\n" +
                    "To build an unsigned release on purpose (e.g. F-Droid), set CITTA_ALLOW_UNSIGNED=1 " +
                    "or pass -PallowUnsignedRelease=true."
                )
            }
            if (!keyPropertiesFile.exists()) {
                logger.warn(
                    "WARNING: android/key.properties not found and the unsigned-release bypass " +
                    "is set; $name produces an UNSIGNED release artifact."
                )
            }
        }
    }
}

flutter {
    source = "../.."
}
