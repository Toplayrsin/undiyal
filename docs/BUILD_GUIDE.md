# Build & Release Engineering Guide

## 1. Prerequisites

* **Operating System**: Windows 10/11 (or macOS / Linux).
* **Flutter SDK**: Version `3.19.0` or higher (`Dart >= 3.3.0`).
* **JDK**: OpenJDK 17 (e.g. Eclipse Temurin 17.0.20+).
* **Android SDK**: Compile SDK `34`, Target SDK `34`, Min SDK `24`.
* **Android NDK**: NDK version **`r27b` (`27.1.12297006`)** located at:
  ```text
  C:\Users\AJAY\AppData\Local\Android\Sdk\ndk\27.1.12297006\
  ```

---

## 2. Development & Dependency Installation

To fetch all packages and generate platform assets:
```bash
flutter pub get
```

To run the application with hot reload on a connected Android phone or emulator:
```bash
flutter run
```

---

## 3. Compiling Standalone Release APKs

To build optimized, standalone `.apk` files installable on any Android phone without a computer or dev server:

```bash
flutter build apk --split-per-abi
```

### Why `--split-per-abi`?
A universal APK bundles all native CPU architectures (`arm64-v8a`, `armeabi-v7a`, `x86_64`), resulting in a ~50–60 MB file. Splitting by ABI compiles dedicated APKs for each architecture:
* **`app-arm64-v8a-release.apk`**: For 95%+ of modern smartphones (download size: **~15–20 MB**).
* **`app-armeabi-v7a-release.apk`**: For legacy 32-bit Android phones.

### Output APK Directory:
```text
build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

---

## 4. Google Play Store Release (AAB)

When publishing to Google Play:
```bash
flutter build appbundle
```
The resulting Android App Bundle (`build/app/outputs/bundle/release/app-release.aab`) allows Google Play to automatically serve optimized slices for each user's device.

---

## 5. ProGuard & R8 Code Shrinking

In `android/app/build.gradle`, code shrinking and resource shrinking are enabled for release builds:
```groovy
buildTypes {
    release {
        signingConfig signingConfigs.debug
        minifyEnabled true
        shrinkResources true
        proguardFiles getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro"
    }
}
```
This removes unused classes, strips dead bytecode, and optimizes the final APK footprint.
