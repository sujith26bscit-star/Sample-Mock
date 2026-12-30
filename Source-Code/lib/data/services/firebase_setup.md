# Connecting Live Firebase (Auth, Firestore, Storage & Messaging)

Mendora already includes and wires all four core Firebase SDKs:

- **Firebase Authentication** (`firebase_auth`) — user login, registration, email-verified password reset, and admin custom-claim RBAC (`role: "admin" | "moderator"`).
- **Cloud Firestore** (`cloud_firestore`) — syncs `users/{uid}`, `work_records`, `favorites/state`, `learning/progress`, `local_repairs`, `recommendations`, `guides/{id}/comments`, and `guides/{id}/ratings`.
- **Firebase Storage** (`firebase_storage`) — stores profile avatars under `users/{uid}/avatar_*.jpg`.
- **Firebase Cloud Messaging** (`firebase_messaging`) — real-time topic alerts on `mendora_repairs`.

## Setup Steps

1. Create a Firebase project and enable **Authentication (Email/Password)**, **Cloud Firestore**, **Firebase Storage**, and **Cloud Messaging**.
2. Register your Android app with package name:
   `com.mendora.mendora`
3. Download `google-services.json` and place it at:
   `Source-Code/android/app/google-services.json`
4. Run `flutterfire configure` from `Source-Code/` (or apply the Google Services Gradle plugin).
5. Rebuild the app — all four services detect Firebase automatically and switch from safe offline demo mode to live cloud sync.
