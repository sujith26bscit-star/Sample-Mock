# Mendora

**Mendora** is a clean, offline-first Flutter Android app that helps users access repair recommendations, follow topic-specific step-by-step guidance, and track completed work.

---

## Features

- **Smart Recommendations (Home):** View prioritized repair recommendations, track completion metrics at a glance, filter by difficulty, and search across all guides.
- **Topic-Specific Guidance:** Browse curated repair topics (`Plumbing`, `Electrical`, `Appliances`, `Carpentry & Doors`, `Walls & Paint`, `HVAC & Airflow`) with safety tips, toolkits, and common symptoms.
- **Interactive Repair Guides:** Follow step-by-step checklists, check off required tools and materials, bookmark guides for later, and log finished repairs directly into your work history.
- **Work Log & Tracking:** Manage `Completed`, `In Progress`, and `Saved` repairs, add custom work records, record actual duration and estimated cost saved, and keep notes on every job.
- **Profile & Preferences:** Light/Dark mode toggle, safety reminders preference, experience level setting, lifetime repair stats, and progress reset option.

---

## Project Structure

```text
Sample-Mock/
├── Source-Code/                    # Flutter Android project (name: mendora)
│   ├── android/                    # Android platform configuration (com.mendora.app)
│   ├── lib/
│   │   ├── main.dart               # App entry point
│   │   ├── app.dart                # Root MaterialApp & theme wiring
│   │   ├── core/
│   │   │   ├── constants/          # App strings, spacing, radii, enums
│   │   │   ├── theme/              # Light & dark Material 3 color palette and themes
│   │   │   └── utils/              # Date, duration, and currency formatters
│   │   ├── data/
│   │   │   ├── models/             # Immutable domain models
│   │   │   ├── repositories/       # Repository abstraction and in-memory implementation
│   │   │   └── seed/               # Curated repair topics, guides, and initial work log
│   │   ├── state/                  # ChangeNotifier controller for app-wide state
│   │   ├── widgets/                # Reusable cards, chips, badges, empty states
│   │   └── screens/                # Splash, shell, Home, Topics, Guide, Work Log, Profile
│   └── test/                       # Unit and widget tests
├── assets/                         # App screenshots and branding notes
│   └── screenshots/
└── apk/                            # Release APK output (reserved for final release commit)
```

---

## Getting Started

### Prerequisites

- Flutter SDK `3.50+` (Dart `3.14+`)
- Android SDK & JDK 17 (for building Android APKs)

### Run Locally

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run
```

### Build Release APK

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\mendora-1.0.0.apk
```
