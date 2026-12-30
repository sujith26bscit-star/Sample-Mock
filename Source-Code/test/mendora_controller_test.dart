import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mendora/core/constants/app_constants.dart';
import 'package:mendora/core/constants/user_role.dart';
import 'package:mendora/core/utils/formatters.dart';
import 'package:mendora/core/utils/geo_utils.dart';
import 'package:mendora/data/models/app_notification.dart';
import 'package:mendora/data/models/guide_comment.dart';
import 'package:mendora/data/models/local_repair_shop.dart';
import 'package:mendora/data/models/repair_recommendation.dart';
import 'package:mendora/data/models/user_profile.dart';
import 'package:mendora/data/models/work_record.dart';
import 'package:mendora/data/services/auth_service.dart';
import 'package:mendora/data/services/cloud_sync_service.dart';
import 'package:mendora/data/services/local_repair_service.dart';
import 'package:mendora/data/services/location_service.dart';
import 'package:mendora/data/services/notification_service.dart';
import 'package:mendora/data/services/storage_service.dart';
import 'package:mendora/state/mendora_controller.dart';

class _FakeStorageService implements StorageService {
  @override
  bool get isFirebaseStorageReady => true;

  @override
  Future<StorageUploadResult> uploadProfileAvatar({
    required String userId,
    required String localFilePath,
  }) async {
    return const StorageUploadResult(
      uploadedToFirebase: true,
      downloadUrl: 'https://firebasestorage.example/avatar.jpg',
    );
  }
}

class _FakeCloudSyncService implements CloudSyncService {
  int profileSyncs = 0;
  int favoriteSyncs = 0;
  int learningSyncs = 0;

  @override
  bool get isFirestoreReady => true;

  @override
  Future<bool> syncUserProfile(String userId, UserProfile profile) async {
    profileSyncs += 1;
    return true;
  }

  @override
  Future<bool> syncWorkRecord(String userId, WorkRecord record) async => true;

  @override
  Future<bool> deleteWorkRecord(String userId, String recordId) async => true;

  @override
  Future<bool> syncFavorites({
    required String userId,
    required List<String> guideIds,
    required List<String> shopIds,
  }) async {
    favoriteSyncs += 1;
    return true;
  }

  @override
  Future<bool> syncGuideRating({
    required String userId,
    required String guideId,
    required int stars,
  }) async =>
      true;

  @override
  Future<bool> syncGuideComment(GuideComment comment) async => true;

  @override
  Future<bool> syncLearningProgress({
    required String userId,
    required Map<String, List<String>> completedLessons,
    required Map<String, int> quizScores,
    required int totalXp,
  }) async {
    learningSyncs += 1;
    return true;
  }

  @override
  Future<bool> syncSubmittedGuide(RepairRecommendation guide) async => true;
}

class _FakeNotificationService implements NotificationService {
  final _stream = StreamController<AppNotification>.broadcast();

  @override
  bool get isFirebaseMessagingReady => true;

  @override
  String? get fcmToken => 'fake-fcm-token';

  @override
  Stream<AppNotification> get onMessage => _stream.stream;

  void emit(AppNotification notification) => _stream.add(notification);

  @override
  Future<void> initialize() async {}

  @override
  Future<void> dispose() => _stream.close();
}

class _FakeLocationService implements LocationService {
  const _FakeLocationService(this.location);
  final LocationSnapshot location;

  @override
  Future<LocationLookupResult> getCurrentLocation() async {
    return LocationLookupResult(
      succeeded: true,
      location: location,
      message: 'GPS updated',
    );
  }
}

class _FakeLocalRepairService implements LocalRepairService {
  const _FakeLocalRepairService(this.shops);
  final List<LocalRepairShop> shops;

  @override
  Future<LocalRepairsResponse> fetchLocalRepairs() async {
    return LocalRepairsResponse(
      shops: shops,
      isFromFirebase: true,
      statusNote: 'Live Firestore test data',
    );
  }

  @override
  Future<({LocalRepairShop shop, bool savedToFirebase})> submitLocalRepair(
    LocalRepairShop shop,
  ) async {
    return (shop: shop, savedToFirebase: true);
  }
}

void main() {
  group('Formatters', () {
    test('formats durations cleanly', () {
      expect(Formatters.durationMinutes(0), '0 min');
      expect(Formatters.durationMinutes(25), '25 min');
      expect(Formatters.durationMinutes(60), '1h');
      expect(Formatters.durationMinutes(95), '1h 35m');
    });

    test('formats currency rounded to whole dollars', () {
      expect(Formatters.currency(140), '\$140');
      expect(Formatters.currency(45.6), '\$46');
    });

    test('formats relative dates accurately', () {
      final ref = DateTime(2026, 12, 30, 12);
      expect(Formatters.relativeDate(ref, now: ref), 'Today');
      expect(
        Formatters.relativeDate(DateTime(2026, 12, 29, 9), now: ref),
        'Yesterday',
      );
      expect(
        Formatters.relativeDate(DateTime(2026, 12, 27, 9), now: ref),
        '3 days ago',
      );
      expect(
        Formatters.relativeDate(DateTime(2026, 12, 10, 9), now: ref),
        'Dec 10, 2026',
      );
    });
  });

  group('MendoraController', () {
    late MendoraController controller;

    setUp(() {
      controller = MendoraController();
    });

    test('loads seeded topics, recommendations, and work records', () {
      expect(controller.topics.length, 9);
      expect(controller.recommendations.length, 16);
      expect(
        controller.topics.map((t) => t.id),
        containsAll(['mobile', 'laptop', 'electrical', 'plumbing', 'vehicle']),
      );
      expect(controller.completedCount, 2);
      expect(controller.inProgressCount, 1);
      expect(controller.savedCount, 1);
    });

    test('filters recommendations by search query and difficulty', () {
      controller.setSearchQuery('faucet');
      expect(controller.filteredRecommendations.length, 1);
      expect(controller.filteredRecommendations.first.id, 'rec-leaky-faucet');
      expect(controller.hasActiveFilters, isTrue);

      controller.setSearchQuery('');
      controller.setCategoryFilter('laptop');
      expect(
        controller.filteredRecommendations.every((r) => r.topicId == 'laptop'),
        isTrue,
      );
      expect(
        controller.filteredLocalRepairs
            .every((s) => s.categoryIds.contains('laptop')),
        isTrue,
      );

      controller.setDifficultyFilter(RepairDifficulty.moderate);
      expect(controller.filteredRecommendations.length, 1);
      expect(controller.filteredRecommendations.first.id, 'rec-laptop-overheat');

      controller.clearFilters();
      expect(controller.hasActiveFilters, isFalse);

      // Tool-level search match
      controller.setSearchQuery('toothpick');
      expect(
        controller.filteredRecommendations
            .any((r) => r.id == 'rec-mobile-charging-port'),
        isTrue,
      );

      controller.setSearchQuery('');
      controller.setDifficultyFilter(RepairDifficulty.advanced);
      expect(
        controller.filteredRecommendations
            .every((r) => r.difficulty == RepairDifficulty.advanced),
        isTrue,
      );
    });

    test('completing a repair updates step progress and totals', () {
      final guide = controller.recommendationById('rec-running-toilet')!;
      final beforeCompleted = controller.completedCount;

      controller.completeRepair(
        guide,
        durationMinutes: 18,
        notes: 'Replaced 2-inch flapper.',
      );

      expect(controller.completedCount, beforeCompleted + 1);
      expect(
        controller.statusForRecommendation(guide.id),
        RepairStatus.completed,
      );
      expect(controller.stepProgressFor(guide), 1.0);
      expect(
        controller.recordForRecommendation(guide.id)?.notes,
        'Replaced 2-inch flapper.',
      );
    });

    test('adds, updates, and deletes custom work records', () {
      final initialCount = controller.workRecords.length;
      controller.addCustomWork(
        title: 'Replaced garage weatherstrip',
        topicId: 'carpentry',
        status: RepairStatus.completed,
        durationMinutes: 30,
        costSaved: 120,
        notes: 'Cut to fit 16ft door.',
      );

      expect(controller.workRecords.length, initialCount + 1);
      final added = controller.workRecords
          .firstWhere((r) => r.title == 'Replaced garage weatherstrip');
      expect(added.isCustom, isTrue);

      controller.deleteWorkRecord(added.id);
      expect(controller.workRecords.length, initialCount);
    });

    test('toggling a step on an untracked guide creates an active record', () {
      final guide = controller.recommendationById('rec-drywall-patch')!;
      expect(controller.statusForRecommendation(guide.id), isNull);

      controller.toggleStep(guide, guide.steps.first.id);
      expect(
        controller.statusForRecommendation(guide.id),
        RepairStatus.inProgress,
      );
      expect(controller.stepProgressFor(guide), greaterThan(0));
    });

    test('registers and signs out a user profile cleanly', () {
      expect(controller.isRegistered, isFalse);

      controller.registerUser(
        name: '  Maya Patel ',
        email: 'MAYA@Example.com ',
        phone: '+1 555 204 8899',
      );

      expect(controller.isRegistered, isTrue);
      expect(controller.userProfile?.name, 'Maya Patel');
      expect(controller.userProfile?.email, 'maya@example.com');
      expect(controller.userProfile?.phone, '+1 555 204 8899');
      expect(controller.userProfile?.initials, 'MP');
      expect(controller.hasCompletedOnboarding, isTrue);

      controller.signOut();
      expect(controller.isRegistered, isFalse);
      expect(controller.userProfile, isNull);
    });

    test('signs in, handles invalid credentials, and resets password via auth service', () async {
      final invalid = await controller.signInWithEmail(
        email: 'wrong@mendora.app',
        password: 'wrongpassword',
      );
      expect(invalid.success, isFalse);
      expect(controller.isRegistered, isFalse);

      final valid = await controller.signInWithEmail(
        email: FirebaseAuthService.demoEmail,
        password: FirebaseAuthService.demoPassword,
      );
      expect(valid.success, isTrue);
      expect(controller.isRegistered, isTrue);
      expect(controller.userProfile?.email, FirebaseAuthService.demoEmail);

      final reset = await controller.sendPasswordReset(
        FirebaseAuthService.demoEmail,
      );
      expect(reset.success, isTrue);

      await controller.signOutUser();
      expect(controller.isRegistered, isFalse);
    });

    test('registers and signs in a new account via auth service', () async {
      final registered = await controller.registerWithAuth(
        name: 'Jordan Lee',
        email: 'jordan@mendora.app',
        phone: '+1 555 889 1020',
        password: 'Password#99',
      );
      expect(registered.success, isTrue);
      expect(controller.userProfile?.name, 'Jordan Lee');

      await controller.signOutUser();
      expect(controller.isRegistered, isFalse);

      final login = await controller.signInWithEmail(
        email: 'jordan@mendora.app',
        password: 'Password#99',
      );
      expect(login.success, isTrue);
      expect(controller.userProfile?.email, 'jordan@mendora.app');
    });

    test('completes forgot-password flow using email code verification', () async {
      final sendUnknown = await controller.sendPasswordReset(
        'missing@mendora.app',
      );
      expect(sendUnknown.success, isFalse);

      final sendResult = await controller.sendPasswordReset(
        FirebaseAuthService.demoEmail,
      );
      expect(sendResult.success, isTrue);
      final code = sendResult.verificationCodePreview;
      expect(code, isNotNull);
      expect(code!.length, 6);

      expect(
        controller.verifyPasswordResetCode(
          email: FirebaseAuthService.demoEmail,
          code: '000000',
        ),
        isFalse,
      );
      expect(
        controller.verifyPasswordResetCode(
          email: FirebaseAuthService.demoEmail,
          code: code,
        ),
        isTrue,
      );

      final reset = await controller.completePasswordReset(
        email: FirebaseAuthService.demoEmail,
        code: code,
        newPassword: 'NewStrongPassword#1',
      );
      expect(reset.success, isTrue);

      final oldLogin = await controller.signInWithEmail(
        email: FirebaseAuthService.demoEmail,
        password: FirebaseAuthService.demoPassword,
      );
      expect(oldLogin.success, isFalse);

      final newLogin = await controller.signInWithEmail(
        email: FirebaseAuthService.demoEmail,
        password: 'NewStrongPassword#1',
      );
      expect(newLogin.success, isTrue);
    });

    test('updates editable profile details and avatar selection', () {
      controller.updateUserProfile(
        name: 'Sam Carter',
        email: 'SAM@MENDORA.APP',
        phone: '+1 555 222 3344',
        location: 'Seattle, WA',
        bio: 'DIY plumbing and smart thermostat projects.',
        avatarPresetId: 'bolt',
      );

      expect(controller.userProfile?.name, 'Sam Carter');
      expect(controller.userProfile?.email, 'sam@mendora.app');
      expect(controller.userProfile?.location, 'Seattle, WA');
      expect(controller.userProfile?.bio, 'DIY plumbing and smart thermostat projects.');
      expect(controller.userProfile?.avatarPresetId, 'bolt');

      controller.updateUserProfile(
        name: 'Sam Carter',
        email: 'sam@mendora.app',
        phone: '+1 555 222 3344',
        location: 'Portland, OR',
        clearAvatarPresetId: true,
        avatarPath: '/tmp/avatar.png',
      );

      expect(controller.userProfile?.location, 'Portland, OR');
      expect(controller.userProfile?.avatarPresetId, isNull);
      expect(controller.userProfile?.avatarPath, '/tmp/avatar.png');
    });

    test('parses LocalRepairShop from Firestore map and syncs via service', () async {
      final parsed = LocalRepairShop.fromMap('doc-1', {
        'name': 'Harbor Fixers',
        'categoryIds': ['mobile', 'laptop'],
        'specialty': 'Display & battery repairs',
        'address': '100 Bay St',
        'neighborhood': 'Harbor',
        'distanceKm': 1.4,
        'rating': 4.9,
        'reviewCount': 88,
        'phone': '+1 555 111 2222',
        'hours': 'Open until 7 PM',
        'isOpenNow': true,
        'isVerified': true,
        'priceRange': '\$\$',
      });

      expect(parsed.id, 'doc-1');
      expect(parsed.categoryIds, ['mobile', 'laptop']);
      expect(parsed.toMap()['name'], 'Harbor Fixers');

      final fbController = MendoraController(
        localRepairService: _FakeLocalRepairService([parsed]),
      );
      await fbController.loadLocalRepairs();

      expect(fbController.isLocalRepairsFromFirebase, isTrue);
      expect(fbController.localRepairs.length, 1);
      expect(fbController.localRepairs.first.name, 'Harbor Fixers');
      fbController.dispose();
    });

    test('submits new local shop and DIY repair guide recommendations', () async {
      final fbController = MendoraController(
        localRepairService: const _FakeLocalRepairService([]),
      );
      final beforeShops = fbController.localRepairs.length;

      final savedToCloud = await fbController.submitLocalRepairShop(
        name: 'QuickFix Laptop Bar',
        categoryIds: ['laptop', 'mobile'],
        specialty: 'Screen & thermal service',
        address: '42 Tech Way',
        neighborhood: 'Uptown',
        phone: '+1 555 222 9900',
        hours: 'Open until 8 PM',
        rating: 5.0,
        priceRange: '\$\$',
        distanceKm: 1.8,
      );

      expect(savedToCloud, isTrue);
      expect(fbController.localRepairs.length, beforeShops + 1);
      expect(fbController.localRepairs.first.name, 'QuickFix Laptop Bar');

      final beforeGuides = fbController.recommendations.length;
      final addedGuide = fbController.submitRepairGuide(
        topicId: 'vehicle',
        title: 'Replace Windshield Wiper Blades',
        summary: 'Swap streaked rubber blades for clear rain visibility.',
        difficulty: RepairDifficulty.easy,
        safetyLevel: SafetyLevel.low,
        estimatedMinutes: 10,
        estimatedSavings: 35,
        tools: ['Microfiber towel'],
        stepInstructions: [
          'Lift the wiper arm away from the glass.',
          'Unclip the old blade and snap in the replacement.',
        ],
      );

      expect(fbController.recommendations.length, beforeGuides + 1);
      expect(fbController.recommendationById(addedGuide.id), isNotNull);
      expect(addedGuide.steps.length, 2);
      fbController.dispose();
    });

    test('recalculates shop distances from GPS/preset location and filters by radius', () async {
      final zeroKm = GeoUtils.distanceKm(
        lat1: 37.7749,
        lng1: -122.4194,
        lat2: 37.7749,
        lng2: -122.4194,
      );
      expect(zeroKm, 0.0);

      final westgate = GeolocatorLocationService.neighborhoodPresets
          .firstWhere((p) => p.label == 'Westgate');
      final locController = MendoraController(
        locationService: _FakeLocationService(westgate),
      );

      // Switching to Westgate should bring CellCraft Express Repair nearest.
      await locController.detectDeviceLocation();
      expect(locController.currentLocation.label, 'Westgate');
      expect(locController.localRepairs.first.name, 'CellCraft Express Repair');
      expect(locController.localRepairs.first.distanceKm, lessThan(1.0));

      locController.setSearchRadiusKm(1.0);
      expect(
        locController.filteredLocalRepairs
            .every((s) => s.distanceKm <= 1.0),
        isTrue,
      );
      locController.dispose();
    });

    test('saves and removes favorite repair guides and local shops', () {
      final initialFavs = controller.totalFavoritesCount;
      final guide = controller.recommendationById('rec-mobile-charging-port')!;
      final shop = controller.localRepairs.first;

      controller.toggleSaveRecommendation(guide);
      controller.toggleFavoriteShop(shop.id);

      expect(controller.isGuideFavorite(guide.id), isTrue);
      expect(controller.isShopFavorite(shop.id), isTrue);
      expect(controller.totalFavoritesCount, initialFavs + 2);

      controller.toggleSaveRecommendation(guide);
      controller.toggleFavoriteShop(shop.id);

      expect(controller.isGuideFavorite(guide.id), isFalse);
      expect(controller.isShopFavorite(shop.id), isFalse);
      expect(controller.totalFavoritesCount, initialFavs);
    });

    test('supports guide likes, comments, nested replies, and comment likes', () {
      const guideId = 'rec-mobile-charging-port';
      final baseLikes = controller.guideLikeCount(guideId);
      final initialCount = controller.totalCommentCountForGuide(guideId);

      controller.toggleLikeGuide(guideId);
      expect(controller.isGuideLiked(guideId), isTrue);
      expect(controller.guideLikeCount(guideId), baseLikes + 1);

      controller.addComment(guideId, 'Worked cleanly with a wooden pick!');
      expect(controller.totalCommentCountForGuide(guideId), initialCount + 1);
      final added = controller.commentsForGuide(guideId).first;
      expect(added.isOwn, isTrue);

      controller.toggleCommentLike(guideId, added.id);
      expect(controller.commentsForGuide(guideId).first.likeCount, 1);
      expect(controller.commentsForGuide(guideId).first.isLikedByMe, isTrue);

      controller.addReply(guideId, added.id, 'Thanks for confirming!');
      final reply = controller.commentsForGuide(guideId).first.replies.first;
      expect(reply.text, 'Thanks for confirming!');
      expect(controller.totalCommentCountForGuide(guideId), initialCount + 2);

      controller.toggleReplyLike(guideId, added.id, reply.id);
      expect(
        controller.commentsForGuide(guideId).first.replies.first.likeCount,
        1,
      );

      controller.deleteComment(guideId, added.id);
      expect(controller.totalCommentCountForGuide(guideId), initialCount);
    });

    test('handles 5-star ratings and updates averages without double counting', () {
      const guideId = 'rec-mobile-charging-port';
      final initialCount = controller.guideRatingCount(guideId);

      controller.rateGuide(guideId, 5);
      expect(controller.userGuideRating(guideId), 5);
      expect(controller.guideRatingCount(guideId), initialCount + 1);

      // Updating an existing user rating replaces it instead of adding again.
      controller.rateGuide(guideId, 3);
      expect(controller.userGuideRating(guideId), 3);
      expect(controller.guideRatingCount(guideId), initialCount + 1);

      controller.clearGuideRating(guideId);
      expect(controller.userGuideRating(guideId), isNull);
      expect(controller.guideRatingCount(guideId), initialCount);

      final shop = controller.localRepairs.first;
      final beforeShopCount = shop.reviewCount;
      controller.rateShop(shop.id, 5);
      expect(
        controller.shopRatingSummary(shop).reviewCount,
        beforeShopCount + 1,
      );
      expect(controller.userShopRating(shop.id), 5);
    });

    test('tracks repair tutorial lessons and quiz scores', () {
      expect(controller.tutorials.length, 5);
      final tutorial = controller.tutorials.first;

      expect(controller.tutorialProgress(tutorial), 0.0);
      for (final lesson in tutorial.lessons) {
        controller.toggleLesson(tutorial.id, lesson.id);
      }

      expect(controller.tutorialProgress(tutorial), 1.0);
      expect(controller.completedTutorialsCount, 1);

      controller.recordQuizScore(tutorial.id, tutorial.quiz.length);
      expect(
        controller.quizScoreForTutorial(tutorial.id),
        tutorial.quiz.length,
      );
    });

    test('calculates XP, skill rank, and topic mastery progress', () {
      // Seeded state has 2 completed repairs -> 80 XP (Apprentice)
      expect(controller.totalXp, 80);
      expect(controller.skillRankSummary.rank, 'Apprentice');

      final mobileTutorial = controller.tutorials.firstWhere(
        (t) => t.topicId == 'mobile',
      );
      for (final lesson in mobileTutorial.lessons) {
        controller.toggleLesson(mobileTutorial.id, lesson.id);
      }
      controller.recordQuizScore(mobileTutorial.id, 2);

      // +3*20 lesson XP + 2*15 quiz XP = 80 + 60 + 30 = 170 XP (Fixer)
      expect(controller.totalXp, 170);
      expect(controller.skillRankSummary.rank, 'Fixer');

      final mastery = controller.topicMastery('mobile');
      expect(mastery.lessonsDone, mobileTutorial.lessons.length);
      expect(mastery.progress, greaterThan(0));
      expect(controller.completedTopicCount, greaterThanOrEqualTo(3));
    });

    test('receives real-time Firebase notifications and manages read state', () async {
      final fakeService = _FakeNotificationService();
      final ntfController = MendoraController(
        notificationService: fakeService,
      );
      final initialUnread = ntfController.unreadNotificationCount;

      fakeService.emit(
        AppNotification(
          id: 'live-1',
          title: 'Live FCM Alert',
          body: 'Battery safety check reminder.',
          type: NotificationType.reminder,
          timestamp: DateTime.now(),
          fromFirebase: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(ntfController.unreadNotificationCount, initialUnread + 1);
      expect(ntfController.notifications.first.id, 'live-1');

      ntfController.markNotificationRead('live-1');
      expect(ntfController.unreadNotificationCount, initialUnread);

      ntfController.markAllNotificationsRead();
      expect(ntfController.unreadNotificationCount, 0);

      ntfController.deleteNotification('live-1');
      expect(
        ntfController.notifications.any((n) => n.id == 'live-1'),
        isFalse,
      );

      ntfController.dispose();
      await fakeService.dispose();
    });

    test('enforces role-based access, 2FA PIN, lockout, and audit log on admin login', () async {
      // Standard member cannot verify shops or enter admin panel.
      expect(controller.currentRole, UserRole.user);
      expect(controller.canAccessAdminPanel, isFalse);
      expect(
        controller.toggleShopVerification(controller.localRepairs.first.id),
        isFalse,
      );

      // Wrong PIN counts toward brute-force lockout.
      for (var i = 0; i < FirebaseAuthService.maxAdminAttempts; i++) {
        final failed = await controller.signInAsAdmin(
          email: FirebaseAuthService.demoAdminEmail,
          password: FirebaseAuthService.demoAdminPassword,
          securityPin: '000000',
        );
        expect(failed.success, isFalse);
      }
      expect(controller.isAdminLockedOut, isTrue);

      // Fresh controller verifies valid admin login grants RBAC permissions.
      final fresh = MendoraController();
      final ok = await fresh.signInAsAdmin(
        email: FirebaseAuthService.demoAdminEmail,
        password: FirebaseAuthService.demoAdminPassword,
        securityPin: FirebaseAuthService.demoAdminPin,
      );
      expect(ok.success, isTrue);
      expect(fresh.currentRole, UserRole.admin);
      expect(fresh.canAccessAdminPanel, isTrue);

      final shopId = fresh.localRepairs.first.id;
      final beforeVerified = fresh.localRepairs.first.isVerified;
      expect(fresh.toggleShopVerification(shopId), isTrue);
      expect(fresh.localRepairs.first.isVerified, !beforeVerified);
      expect(fresh.auditLog.length, greaterThanOrEqualTo(2));
      fresh.dispose();
    });

    test('computes admin user and recommendation analytics with RBAC mutations', () async {
      final adminController = MendoraController();
      expect(adminController.totalUsersCount, 6);
      expect(adminController.activeUsersCount, 5);
      expect(adminController.suspendedUsersCount, 1);
      expect(adminController.recommendationsByCategory.length, 9);
      expect(adminController.averageGuideRatingAll, greaterThan(4.0));

      // Standard user cannot suspend users or change roles.
      expect(adminController.toggleManagedUserActive('usr-4'), isFalse);
      expect(
        adminController.updateManagedUserRole('usr-4', UserRole.moderator),
        isFalse,
      );

      final auth = await adminController.signInAsAdmin(
        email: FirebaseAuthService.demoAdminEmail,
        password: FirebaseAuthService.demoAdminPassword,
        securityPin: FirebaseAuthService.demoAdminPin,
      );
      expect(auth.success, isTrue);

      expect(adminController.toggleManagedUserActive('usr-4'), isTrue);
      expect(adminController.suspendedUsersCount, 2);
      expect(
        adminController.updateManagedUserRole('usr-4', UserRole.moderator),
        isTrue,
      );
      expect(
        adminController.managedUsers.firstWhere((u) => u.id == 'usr-4').role,
        UserRole.moderator,
      );
      adminController.dispose();
    });

    test('syncs profile avatar to Storage and data to Cloud Firestore', () async {
      final fakeSync = _FakeCloudSyncService();
      final fakeStorage = _FakeStorageService();
      final syncController = MendoraController(
        cloudSyncService: fakeSync,
        storageService: fakeStorage,
      );

      syncController.updateUserProfile(
        name: 'Cloud Tester',
        email: 'cloud@mendora.app',
        phone: '+1 555 999 0000',
        avatarPath: '/local/avatar.jpg',
      );

      final ok = await syncController.syncAllToCloud();
      expect(ok, isTrue);
      expect(
        syncController.userProfile?.avatarUrl,
        'https://firebasestorage.example/avatar.jpg',
      );
      expect(fakeSync.profileSyncs, 1);
      expect(fakeSync.favoriteSyncs, 1);
      expect(fakeSync.learningSyncs, 1);
      expect(syncController.lastCloudSyncAt, isNotNull);
      syncController.dispose();
    });

    test('resetProgress restores initial seeded state', () {
      controller.addCustomWork(
        title: 'Temporary test repair',
        topicId: 'walls',
        status: RepairStatus.completed,
        durationMinutes: 10,
        costSaved: 20,
      );
      controller.setSearchQuery('xyz');

      controller.resetProgress();

      expect(controller.searchQuery, isEmpty);
      expect(controller.completedCount, 2);
      expect(
        controller.workRecords.any((r) => r.title == 'Temporary test repair'),
        isFalse,
      );
    });
  });
}
