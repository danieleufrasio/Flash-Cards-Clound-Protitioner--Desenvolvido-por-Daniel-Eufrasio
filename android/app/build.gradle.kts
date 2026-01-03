plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.aws_flashcards"
    compileSdk = 35

    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.example.aws_flashcards"
        minSdk = flutter.minSdkVersion
        targetSdk = 35
        versionCode = 1
        versionName = "1.0.0"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        debug {
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}

afterEvaluate {
    tasks.named("assembleRelease") {
        doLast {
            val apkFile = file("${buildDir}/outputs/flutter-apk/app-release.apk")
            if (apkFile.exists()) {
                println("APK gerado em: ${apkFile.absolutePath}")
                // Opcional: copia para local custom
                val customApk = file("../../build/app/outputs/flutter-apk/app-release.apk")
                customApk.parentFile.mkdirs()
                apkFile.copyTo(customApk, true)
                println("APK copiado para: ${customApk.absolutePath}")
            } else {
                println("APK não encontrado em: ${apkFile.absolutePath}")
            }
        }
    }
}
