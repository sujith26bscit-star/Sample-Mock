# Connecting Live Firebase Authentication

Mendora already includes `firebase_core`, `firebase_auth`, and a safe `FirebaseAuthService` wrapper that activates live Firebase Authentication automatically once configured.

## Setup Steps

1. Create a Firebase project in the Firebase Console and enable **Authentication → Sign-in method → Email/Password**.
2. Register your Android app with package name:
   `com.mendora.mendora`
3. Download `google-services.json` and place it at:
   `Source-Code/android/app/google-services.json`
4. Apply the Google Services Gradle plugin (or run `flutterfire configure` from `Source-Code/`).
5. Rebuild the app — `FirebaseAuthService.initialize()` detects Firebase automatically and switches from Demo Mode to live Firebase Auth.
