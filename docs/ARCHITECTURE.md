# Mendora Architecture Guide

Mendora follows a clean, offline-first, layered Flutter architecture designed for clarity, performance, and testability.

## Layer Overview

```text
lib/
├── core/         # Constants, UserRole RBAC matrix, Blue & White Material 3 theme, utilities
├── data/
│   ├── models/   # Immutable domain models (RepairTopic, RepairRecommendation, WorkRecord, UserProfile, LocalRepairShop, GuideComment, RepairTutorial, AppNotification)
│   ├── repositories/
│   ├── seed/     # Curated categories, repair guides, and learning tutorials
│   └── services/ # Firebase Auth, Cloud Firestore, Firebase Storage, FCM, and Geolocator adapters
├── state/        # MendoraController (ChangeNotifier) with O(1) topic cache & memoized filters
├── widgets/      # Reusable UI components (MendoraLogoMark, ProfileAvatar, StarRatingBar, CommentsSection, etc.)
└── screens/      # Feature screens from Splash/Onboarding through Admin Analytics Console
```

## Firebase Graceful Degradation

Every Firebase service (`FirebaseAuthService`, `FirestoreLocalRepairService`, `FirestoreCloudSyncService`, `FirebaseStorageService`, `FirebaseNotificationService`) checks whether `Firebase.apps.isNotEmpty`. When `google-services.json` is absent, Mendora remains fully functional using clean local demo fallbacks and switches automatically to live cloud backends once configured.

## Role-Based Access Control (RBAC)

- **Member (`user`):** Browse guides, submit tips/shops, save favorites, rate, comment, learn, and log work.
- **Moderator (`moderator`):** All member permissions plus shop verification and comment moderation.
- **Administrator (`admin`):** Full platform console access including user management, catalog curation, and security audit logs.
