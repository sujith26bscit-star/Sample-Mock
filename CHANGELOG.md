# Changelog

All notable changes to **Mendora** (`v1.0.0`) are documented below.

## [1.0.0] - 2026-12-30

### Added
- Clean Flutter Android architecture with custom Blue & White Material 3 theme and dark mode.
- Animated splash screen with custom vector `MendoraLogoMark` and 3-screen onboarding flow.
- User registration, Firebase Authentication login, and 3-step email-verified forgot-password flow.
- Editable user profile with `image_picker` (Gallery/Camera) and curated blue avatar presets.
- Repair categories (`Mobile`, `Laptop`, `Vehicle`, `Electrical`, `Plumbing`, `Appliances`, `Carpentry & Doors`, `Walls & Paint`, `HVAC & Airflow`) with 16 detailed guides.
- Cloud Firestore local repair shop recommendations with `geolocator` GPS distance calculation, radius filters, and 24/7 filter.
- Community submission forms for both trusted local shops and DIY repair guides.
- Deep search, category/difficulty filters, quick search suggestion chips, and symptom diagnostic finder.
- Saved Favorites (Guides & Local Shops), threaded comments/replies, likes, and 5-star ratings.
- Interactive Tutorials & Learning Hub with quizzes, XP, skill ranks, milestone badges, and seasonal maintenance checklist.
- Real-time Firebase Cloud Messaging notifications inbox with unread badge and test-push simulator.
- Role-based Admin Login (2FA PIN + 60s lockout) and 3-tab Admin Analytics Console (`Overview`, `Users`, `Catalog`) with audit log.
- Full Firebase Auth, Firestore, Storage, and Messaging sync services plus Firestore/Storage security rules and GitHub Actions CI.
- Work log savings breakdown chart and clipboard summary exporter.
