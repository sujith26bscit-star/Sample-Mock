# Mendora

**Mendora** is a clean, offline-ready Flutter Android application with a professional **Blue & White** Material 3 UI that helps users access repair recommendations, follow topic-specific step-by-step guidance, discover local repair shops, learn through interactive tutorials, and track completed work.

---

## Core Features

| Area | Highlights |
| --- | --- |
| **Brand & Onboarding** | Animated splash screen with custom vector `MendoraLogoMark`, 3-screen onboarding tour, and dark mode support |
| **Authentication & Security** | Registration (name, email, phone, password + strength meter), Firebase Auth login, 3-step email-verified forgot password, editable profile with photo/avatar picker, and RBAC Admin login (2FA PIN + 60s lockout) |
| **Repair Categories** | **Mobile**, **Laptop**, **Vehicle**, **Electrical**, **Plumbing**, Appliances, Carpentry & Doors, Walls & Paint, and HVAC & Airflow (16 detailed step-by-step guides) |
| **Search & Diagnostics** | Deep search (titles, tools, steps, symptoms), popular search chips, category/difficulty filters, and a symptom-based Quick Diagnostic Finder |
| **Local Repair Shops** | Cloud Firestore `local_repairs` integration, `geolocator` GPS distance calculation, neighborhood presets, radius filters, `Open Now` / `24/7` filters, ratings, and visit logging |
| **Community Engagement** | Submit new local shop or DIY guide recommendations, save Favorites (Guides & Shops), like guides, post comments & nested replies, and submit 5-star ratings |
| **Learning & Tracking** | Tutorials & Learning Hub with expandable lessons and quizzes, XP & skill ranks (`Apprentice` → `Master Technician`), milestone badges, topic mastery breakdown, Work Log with savings chart, export summary, and seasonal maintenance checklist |
| **Real-Time Alerts & Admin** | Firebase Cloud Messaging inbox (`mendora_repairs`) with unread badge, and 3-tab Admin Dashboard (`Overview`, `Users`, `Catalog`) with analytics and audit log |

---

## Firebase Integration

All four Firebase SDKs are integrated with safe offline fallback when `google-services.json` is not yet configured:

- **Authentication** (`firebase_auth`)
- **Cloud Firestore** (`cloud_firestore`) — see [firestore_schema.md](Source-Code/lib/data/services/firestore_schema.md)
- **Storage** (`firebase_storage`)
- **Cloud Messaging** (`firebase_messaging`)

See [firebase_setup.md](Source-Code/lib/data/services/firebase_setup.md) and security rules under [firebase/](firebase/).

---

## Development & Verification

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

For architecture notes, see [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). For release history, see [CHANGELOG.md](CHANGELOG.md).
