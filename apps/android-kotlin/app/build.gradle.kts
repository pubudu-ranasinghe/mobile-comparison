plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.compose)
}

android {
    namespace = "com.example.pocket.kotlin"
    // Compose 1.13 needs API 37.1 or later to compile against.
    compileSdk { version = release(37) { minorApiLevel = 1 } }

    defaultConfig {
        applicationId = "com.example.pocket.kotlin"
        minSdk = 28
        targetSdk = 37
        versionCode = 1
        versionName = "1.0"
        // Measured builds are arm64 only. CI passes -Pabi=x86_64 for its emulator smoke test.
        ndk { abiFilters += providers.gradleProperty("abi").getOrElse("arm64-v8a") }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"))
            // Debug key so the release APK installs for measuring. Not for publishing.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures { compose = true }
}

dependencies {
    implementation(project(":core"))
    implementation(platform(libs.compose.bom))
    implementation(libs.compose.foundation)
    implementation(libs.activity.compose)
}
