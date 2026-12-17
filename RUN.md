# How to Run & Build Pooja Chant App

## 1. Install Dependencies
```bash
/home/manish/flutter/bin/flutter pub get
```

## 2. Static Analysis
```bash
/home/manish/flutter/bin/flutter analyze
```

## 3. Run Unit Tests
```bash
NO_PROXY=127.0.0.1,localhost /home/manish/flutter/bin/flutter test
```

## 4. Run on Connected Android Device / Emulator
```bash
/home/manish/flutter/bin/flutter devices
/home/manish/flutter/bin/flutter run
```

## 5. Build Release APK (Offline-First)
```bash
/home/manish/flutter/bin/flutter build apk --release
```
The APK will be generated at:
`build/app/outputs/flutter-apk/app-release.apk`

## 6. Install Release APK via ADB
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```
