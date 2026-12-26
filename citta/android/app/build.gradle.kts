import com.android.build.gradle.internal.api.ApkVariantOutputImpl
import java.io.File
import java.io.IOException
import java.io.InputStreamReader
import java.io.StringReader
import java.nio.charset.CharacterCodingException
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keyPropertiesFile = rootProject.file("key.properties")

// Reads android/key.properties, or returns no properties if it's absent
// (issue #163). The file is decoded as strict UTF-8 rather than the ISO-8859-1
// that Properties.load(InputStream) assumes, so a non-ASCII password saved as
// UTF-8 is read correctly. A file that isn't valid UTF-8 (one saved as
// Latin-1, say) fails here with a clear message instead of later as a wrong
// keystore password. A leading byte order mark is dropped so it doesn't
// become part of the first key's name. The stream is closed after reading.
// Backslash escapes are still processed, as in any .properties file.
fun loadKeyProperties(): Properties {
    if (!keyPropertiesFile.exists()) return Properties()
    val text = try {
        keyPropertiesFile.inputStream().use {
            InputStreamReader(it, Charsets.UTF_8.newDecoder()).readText()
        }
    } catch (e: CharacterCodingException) {
        throw GradleException(
            "\nandroid/key.properties is not valid UTF-8; save it as UTF-8.\n" +
            "See android/key.properties.example and, at the repo root, docs/android-signing-key.md.",
            e
        )
    } catch (e: IOException) {
        // A directory named key.properties, or a file without read permission.
        throw GradleException(
            "\nandroid/key.properties can't be read: ${e.message}\n" +
            "See android/key.properties.example and, at the repo root, docs/android-signing-key.md.",
            e
        )
    }
    return Properties().apply { load(StringReader(text.removePrefix("\uFEFF"))) }
}

val keyProperties = loadKeyProperties()

// The release-signing fields android/key.properties must set (issue #157).
val requiredKeyProperties = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")

// Returns the signing fields from android/key.properties. Fails with one
// error naming every missing field, so a typo or an incomplete copy of
// key.properties.example isn't reported as a raw Kotlin cast error. An empty
// or whitespace-only value counts as missing. Values are returned as written.
fun requireKeyProperties(): Map<String, String> {
    val missing = requiredKeyProperties.filter { keyProperties.getProperty(it).isNullOrBlank() }
    if (missing.isNotEmpty()) {
        throw GradleException(
            "\nandroid/key.properties is missing: ${missing.joinToString(", ")}\n" +
            "See android/key.properties.example and, at the repo root, docs/android-signing-key.md."
        )
    }
    return requiredKeyProperties.associateWith { keyProperties.getProperty(it) }
}

// Resolves the storeFile value from android/key.properties to the keystore
// (issue #163). Surrounding whitespace is trimmed, since a trailing space would
// otherwise point at a file that doesn't exist, and a leading ~/ is expanded
// to the user's home directory: $HOME, as in the shell, or the JVM's
// user.home if HOME isn't an existing directory (unset, or a Cygwin-style
// /home/... on Windows). Only ~/ is expanded, not ~, ~user/ or ~\. Other
// relative paths resolve from android/app/, as before. Fails with the
// resolved path if it's missing, a directory or unreadable, so a wrong path is
// reported at configuration time rather than inside the signing task.
// Only storeFile is normalised: the passwords and keyAlias are used exactly as
// written (bar the leading spaces .properties always drops), since a password
// may really end in spaces.
fun resolveStoreFile(path: String): File {
    val trimmed = path.trim()
    val expanded = if (trimmed.startsWith("~/")) {
        val home = System.getenv("HOME")?.takeIf {
            it.isNotBlank() && File(it).isDirectory
        } ?: System.getProperty("user.home")
        home + trimmed.substring(1)
    } else {
        trimmed
    }
    val store = project.file(expanded)
    val problem = when {
        !store.exists() -> "not found"
        !store.isFile -> "is not a file"
        !store.canRead() -> "can't be read"
        else -> null
    }
    if (problem != null) {
        throw GradleException(
            "\nandroid/key.properties storeFile $problem: ${store.absolutePath}\n" +
            "See android/key.properties.example and, at the repo root, docs/android-signing-key.md."
        )
    }
    return store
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
    // compileSdk and targetSdk are pinned rather than taken from the Flutter
    // SDK (issue #124), so a Flutter upgrade can't silently change the app's
    // runtime behavior. Google Play requires new apps and updates to target
    // API 36 (Android 16) since August 31, 2026, and the minimum rises every
    // August. Before bumping, read docs/android-target-sdk.md.
    compileSdk = 36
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
            val signing = requireKeyProperties()
            create("release") {
                keyAlias = signing.getValue("keyAlias")
                keyPassword = signing.getValue("keyPassword")
                storeFile = resolveStoreFile(signing.getValue("storeFile"))
                storePassword = signing.getValue("storePassword")
            }
        }
    }

    defaultConfig {
        applicationId = "com.hkadekar.citta"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        // N * 10: per-ABI APKs add their digit below (issue #214).
        versionCode = flutter.versionCode * 10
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

// One APK per ABI (`flutter build apk --split-per-abi`, issue #214): each
// gets the pubspec build number N * 10 + its digit, so 0.4.1+6 builds 61, 62
// and 63. The ABI digit is last so a newer release always has higher codes
// than an older one, which F-Droid needs. Flutter's own scheme
// (1000 * digit + versionCode) puts it first; this runs after Flutter's and
// replaces it. fdroid/metadata/com.hkadekar.citta.yml gives each ABI's build
// entry the same code (citta/test/platform/fdroid_metadata_test.dart checks
// this map). A universal APK or an app bundle has no ABI filter and keeps
// N * 10 (60 for +6): above every earlier release's APKs, so a phone with
// any of them can update to it.
val abiCodes = mapOf("armeabi-v7a" to 1, "arm64-v8a" to 2, "x86_64" to 3)
android.applicationVariants.configureEach {
    val variant = this
    variant.outputs.forEach { output ->
        val abiVersionCode = abiCodes[output.filters.find { it.filterType == "ABI" }?.identifier]
        if (abiVersionCode != null) {
            (output as ApkVariantOutputImpl).versionCodeOverride = variant.versionCode + abiVersionCode
        }
    }
}
