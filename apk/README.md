# apk/

Release APKs for **Mendora** are copied here at the final release step after `flutter build apk --release`.

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\mendora-1.0.0.apk
```

Do not edit generated APK binaries by hand.
