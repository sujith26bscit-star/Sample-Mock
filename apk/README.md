# apk/

Release APKs for **Mendora** are placed here after `flutter build apk --release`.

## Latest Verified Release Build

- **Artifact:** `mendora-1.0.0.apk` (reserved for final commit #41)
- **Package ID:** `com.mendora.mendora`
- **Version:** `1.0.0` (`versionCode: 1`)
- **Size:** `53.92 MB` (`56,535,291` bytes)
- **SDK Levels:** `minSdk 24` / `targetSdk 36` / `compileSdk 36`
- **SHA-256:** `C8886BF3178D09DFEB581D51E3CC65C2FD236965E711F77CADC830E4EA21D2A8`
- **Verified Permissions:** `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `POST_NOTIFICATIONS`, `INTERNET`, `WAKE_LOCK`, `ACCESS_NETWORK_STATE`, `com.google.android.c2dm.permission.RECEIVE`

## Build & Install

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\mendora-1.0.0.apk

# Install on a connected Android device or emulator:
adb install -r ..\apk\mendora-1.0.0.apk
```

Do not edit generated APK binaries by hand.
