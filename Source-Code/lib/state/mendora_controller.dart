import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/user_role.dart';
import '../core/utils/geo_utils.dart';
import '../data/models/app_notification.dart';
import '../data/models/guide_comment.dart';
import '../data/models/local_repair_shop.dart';
import '../data/models/repair_recommendation.dart';
import '../data/models/repair_step.dart';
import '../data/models/repair_topic.dart';
import '../data/models/repair_tutorial.dart';
import '../data/models/user_profile.dart';
import '../data/models/work_record.dart';
import '../data/repositories/mendora_repository.dart';
import '../data/seed/tutorial_seed.dart';
import '../data/services/auth_service.dart';
import '../data/services/cloud_sync_service.dart';
import '../data/services/local_repair_service.dart';
import '../data/services/location_service.dart';
import '../data/services/notification_service.dart';
import '../data/services/storage_service.dart';

class MendoraController extends ChangeNotifier {
  MendoraController({
    MendoraRepository? repository,
    AuthService? authService,
    LocalRepairService? localRepairService,
    LocationService? locationService,
    NotificationService? notificationService,
    CloudSyncService? cloudSyncService,
    StorageService? storageService,
  })  : _repository = repository ?? const InMemoryMendoraRepository(),
        _authService = authService ?? FirebaseAuthService(),
        _localRepairService =
            localRepairService ?? const FirestoreLocalRepairService(),
        _locationService =
            locationService ?? const GeolocatorLocationService(),
        _notificationService =
            notificationService ?? FirebaseNotificationService(),
        _cloudSyncService =
            cloudSyncService ?? const FirestoreCloudSyncService(),
        _storageService = storageService ?? const FirebaseStorageService() {
    _loadInitialData();
    _userProfile = _authService.currentUser;
    _localRepairs = _recalculateShopDistances(
      FirestoreLocalRepairService.sampleShops,
      _currentLocation,
    );
    _notificationSub = _notificationService.onMessage.listen((incoming) {
      if (!_pushNotificationsEnabled) return;
      _notifications.insert(0, incoming);
      notifyListeners();
    });
  }

  final MendoraRepository _repository;
  final AuthService _authService;
  final LocalRepairService _localRepairService;
  final LocationService _locationService;
  final NotificationService _notificationService;
  final CloudSyncService _cloudSyncService;
  final StorageService _storageService;
  StreamSubscription<AppNotification>? _notificationSub;
  DateTime? _lastCloudSyncAt;
  bool _isSyncingCloud = false;

  late List<RepairTopic> _topics;
  final Map<String, RepairTopic> _topicMap = {};
  late List<RepairRecommendation> _recommendations;
  late List<WorkRecord> _workRecords;
  late List<LocalRepairShop> _localRepairs;
  List<RepairRecommendation>? _cachedFilteredRecommendations;
  List<LocalRepairShop>? _cachedFilteredLocalRepairs;

  bool _isLoadingLocalRepairs = false;
  bool _isLocalRepairsFromFirebase = false;
  String? _localRepairsStatusNote =
      'Firestore ready • Tap refresh to sync from local_repairs collection.';
  LocationSnapshot _currentLocation = GeolocatorLocationService.defaultLocation;
  double? _searchRadiusKm;
  bool _isDetectingLocation = false;
  String? _locationStatusNote;

  final Map<String, Set<String>> _completedStepsByGuide = {};
  final Map<String, Set<String>> _checkedToolsByGuide = {};
  final Set<String> _favoriteGuideIds = {};
  final Set<String> _favoriteShopIds = {};
  final Set<String> _likedGuideIds = {};
  final Map<String, int> _baseGuideLikes = {};
  final Map<String, ({double avg, int count})> _baseGuideRatings = {};
  final Map<String, int> _userGuideRatings = {};
  final Map<String, int> _userShopRatings = {};
  final Map<String, List<GuideComment>> _commentsByGuide = {};
  final Map<String, Set<String>> _completedLessonsByTutorial = {};
  final Map<String, int> _quizScoresByTutorial = {};
  final List<AppNotification> _notifications = [];
  final List<AdminAuditEvent> _auditLog = [];
  final List<ManagedUser> _managedUsers = [];
  bool _pushNotificationsEnabled = true;

  String _searchQuery = '';
  String? _categoryFilter;
  RepairDifficulty? _difficultyFilter;
  bool _isDarkMode = false;
  bool _safetyRemindersEnabled = true;
  bool _hasCompletedOnboarding = false;
  UserProfile? _userProfile;
  ExperienceLevel _experienceLevel = ExperienceLevel.beginner;
  int _customCounter = 200;

  void _loadInitialData() {
    _topics = List.of(_repository.fetchTopics());
    _topicMap
      ..clear()
      ..addEntries(_topics.map((t) => MapEntry(t.id, t)));
    _recommendations = List.of(_repository.fetchRecommendations());
    _workRecords = _repository.fetchInitialWorkRecords();
    _invalidateCaches();

    _completedStepsByGuide.clear();
    _checkedToolsByGuide.clear();
    _favoriteGuideIds.clear();
    _favoriteShopIds.clear();
    _likedGuideIds.clear();
    _userGuideRatings.clear();
    _userShopRatings.clear();
    _completedLessonsByTutorial.clear();
    _quizScoresByTutorial.clear();
    _seedEngagementData();
    _seedNotifications();
    _seedManagedUsers();

    // Sync initial step progress and favorites with seeded work records.
    for (final record in _workRecords) {
      final recId = record.recommendationId;
      if (recId == null) continue;
      if (record.status == RepairStatus.saved) {
        _favoriteGuideIds.add(recId);
      }
      final rec = recommendationById(recId);
      if (rec == null) continue;
      if (record.status == RepairStatus.completed) {
        _completedStepsByGuide[recId] = rec.steps.map((s) => s.id).toSet();
        _checkedToolsByGuide[recId] = rec.tools.toSet();
      } else if (record.status == RepairStatus.inProgress && rec.steps.isNotEmpty) {
        _completedStepsByGuide[recId] =
            rec.steps.take(2).map((s) => s.id).toSet();
        _checkedToolsByGuide[recId] = rec.tools.take(2).toSet();
      }
    }
  }

  List<RepairTopic> get topics => List.unmodifiable(_topics);
  List<RepairRecommendation> get recommendations =>
      List.unmodifiable(_recommendations);
  List<WorkRecord> get workRecords {
    final sorted = List<WorkRecord>.of(_workRecords)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List.unmodifiable(sorted);
  }

  String get searchQuery => _searchQuery;
  String? get categoryFilter => _categoryFilter;
  RepairDifficulty? get difficultyFilter => _difficultyFilter;
  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _categoryFilter != null ||
      _difficultyFilter != null;
  bool get isDarkMode => _isDarkMode;
  bool get safetyRemindersEnabled => _safetyRemindersEnabled;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  UserProfile? get userProfile => _userProfile;
  bool get isRegistered => _userProfile != null;
  bool get isFirebaseReady => _authService.isFirebaseReady;
  List<LocalRepairShop> get localRepairs => List.unmodifiable(_localRepairs);
  bool get isLoadingLocalRepairs => _isLoadingLocalRepairs;
  bool get isLocalRepairsFromFirebase => _isLocalRepairsFromFirebase;
  String? get localRepairsStatusNote => _localRepairsStatusNote;
  LocationSnapshot get currentLocation => _currentLocation;
  double? get searchRadiusKm => _searchRadiusKm;
  bool get isDetectingLocation => _isDetectingLocation;
  String? get locationStatusNote => _locationStatusNote;
  ExperienceLevel get experienceLevel => _experienceLevel;

  int get completedCount =>
      _workRecords.where((r) => r.status == RepairStatus.completed).length;

  int get inProgressCount =>
      _workRecords.where((r) => r.status == RepairStatus.inProgress).length;

  int get savedCount =>
      _workRecords.where((r) => r.status == RepairStatus.saved).length;

  int get totalMinutesLogged => _workRecords
      .where((r) => r.status == RepairStatus.completed)
      .fold(0, (sum, r) => sum + r.durationMinutes);

  double get totalCostSaved => _workRecords
      .where((r) => r.status == RepairStatus.completed)
      .fold(0.0, (sum, r) => sum + r.costSaved);

  double get completionRate {
    if (_workRecords.isEmpty) return 0;
    return completedCount / _workRecords.length;
  }

  void _invalidateCaches() {
    _cachedFilteredRecommendations = null;
    _cachedFilteredLocalRepairs = null;
  }

  @override
  void notifyListeners() {
    _invalidateCaches();
    super.notifyListeners();
  }

  List<RepairRecommendation> get filteredRecommendations {
    final cached = _cachedFilteredRecommendations;
    if (cached != null) return cached;
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _recommendations.where((rec) {
      if (_categoryFilter != null && rec.topicId != _categoryFilter) {
        return false;
      }
      if (_difficultyFilter != null && rec.difficulty != _difficultyFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      final topic = topicById(rec.topicId);
      final matchesTopic = topic.name.toLowerCase().contains(query);
      final matchesTitle = rec.title.toLowerCase().contains(query);
      final matchesSummary = rec.summary.toLowerCase().contains(query);
      final matchesTags = rec.tags.any((t) => t.toLowerCase().contains(query));
      final matchesTools =
          rec.tools.any((t) => t.toLowerCase().contains(query));
      final matchesSteps = rec.steps.any(
        (s) =>
            s.title.toLowerCase().contains(query) ||
            s.instruction.toLowerCase().contains(query),
      );
      return matchesTitle ||
          matchesSummary ||
          matchesTopic ||
          matchesTags ||
          matchesTools ||
          matchesSteps;
    }).toList();

    filtered.sort((a, b) {
      final scoreA = _effectivePriority(a);
      final scoreB = _effectivePriority(b);
      return scoreB.compareTo(scoreA);
    });
    final unmodifiable = List<RepairRecommendation>.unmodifiable(filtered);
    _cachedFilteredRecommendations = unmodifiable;
    return unmodifiable;
  }

  int _effectivePriority(RepairRecommendation rec) {
    var score = rec.priorityScore;
    final status = statusForRecommendation(rec.id);
    if (status == RepairStatus.inProgress) score += 20;
    if (status == RepairStatus.completed) score -= 25;

    switch (_experienceLevel) {
      case ExperienceLevel.beginner:
        if (rec.difficulty == RepairDifficulty.easy) score += 8;
        if (rec.difficulty == RepairDifficulty.advanced) score -= 10;
      case ExperienceLevel.intermediate:
        if (rec.difficulty == RepairDifficulty.moderate) score += 6;
      case ExperienceLevel.pro:
        if (rec.difficulty == RepairDifficulty.advanced) score += 12;
    }
    return score;
  }

  RepairTopic topicById(String topicId) {
    return _topicMap[topicId] ?? _topics.first;
  }

  RepairRecommendation? recommendationById(String id) {
    for (final rec in _recommendations) {
      if (rec.id == id) return rec;
    }
    return null;
  }

  List<RepairRecommendation> recommendationsForTopic(String topicId) {
    return _recommendations.where((r) => r.topicId == topicId).toList()
      ..sort((a, b) => b.priorityScore.compareTo(a.priorityScore));
  }

  WorkRecord? recordForRecommendation(String recommendationId) {
    for (final record in _workRecords) {
      if (record.recommendationId == recommendationId) return record;
    }
    return null;
  }

  RepairStatus? statusForRecommendation(String recommendationId) {
    return recordForRecommendation(recommendationId)?.status;
  }

  bool isSaved(String recommendationId) {
    return _favoriteGuideIds.contains(recommendationId) ||
        statusForRecommendation(recommendationId) == RepairStatus.saved;
  }

  bool isGuideFavorite(String recommendationId) =>
      _favoriteGuideIds.contains(recommendationId);

  bool isShopFavorite(String shopId) => _favoriteShopIds.contains(shopId);

  List<RepairRecommendation> get favoriteGuides => _recommendations
      .where((r) => _favoriteGuideIds.contains(r.id))
      .toList();

  List<LocalRepairShop> get favoriteShops =>
      _localRepairs.where((s) => _favoriteShopIds.contains(s.id)).toList();

  int get totalFavoritesCount =>
      favoriteGuides.length + favoriteShops.length;

  void _seedEngagementData() {
    _baseGuideLikes.clear();
    _baseGuideRatings.clear();
    for (var i = 0; i < _recommendations.length; i++) {
      final id = _recommendations[i].id;
      _baseGuideLikes[id] = 12 + (i * 5) % 29;
      _baseGuideRatings[id] = (
        avg: 4.3 + ((i * 2) % 7) * 0.1,
        count: 14 + (i * 7) % 45,
      );
    }

    final now = DateTime.now();
    _commentsByGuide
      ..clear()
      ..addAll({
        'rec-mobile-charging-port': [
          GuideComment(
            id: 'cmt-101',
            guideId: 'rec-mobile-charging-port',
            authorName: 'Priya Nair',
            text:
                'A wooden toothpick pulled out a surprising ball of lint. Fast charging started working right away!',
            createdAt: now.subtract(const Duration(days: 1)),
            likeCount: 14,
            replies: [
              CommentReply(
                id: 'rep-101',
                authorName: 'Daniel Brooks',
                text:
                    'Same here — avoiding metal needles definitely saved my connector pins.',
                createdAt: now.subtract(const Duration(hours: 16)),
                likeCount: 6,
              ),
            ],
          ),
        ],
        'rec-leaky-faucet': [
          GuideComment(
            id: 'cmt-102',
            guideId: 'rec-leaky-faucet',
            authorName: 'Marcus Chen',
            text:
                'Taking a phone photo before pulling the retaining clip made reassembly super easy.',
            createdAt: now.subtract(const Duration(days: 2)),
            likeCount: 9,
          ),
        ],
        'rec-laptop-overheat': [
          GuideComment(
            id: 'cmt-103',
            guideId: 'rec-laptop-overheat',
            authorName: 'Sofia Alvarez',
            text:
                'CPU temps dropped almost 12°C after clearing the exhaust fins and holding the fan blades still.',
            createdAt: now.subtract(const Duration(days: 3)),
            likeCount: 18,
          ),
        ],
      });
  }

  bool isGuideLiked(String guideId) => _likedGuideIds.contains(guideId);

  int? userGuideRating(String guideId) => _userGuideRatings[guideId];

  int guideRatingCount(String guideId) {
    final baseCount = _baseGuideRatings[guideId]?.count ?? 0;
    return baseCount + (_userGuideRatings.containsKey(guideId) ? 1 : 0);
  }

  double guideAverageRating(String guideId) {
    final base = _baseGuideRatings[guideId];
    final userStars = _userGuideRatings[guideId];
    if (base == null) {
      return userStars?.toDouble() ?? 0.0;
    }
    if (userStars == null) return base.avg;
    final totalSum = (base.avg * base.count) + userStars;
    return totalSum / (base.count + 1);
  }

  void rateGuide(String guideId, int stars) {
    _userGuideRatings[guideId] = stars.clamp(1, 5);
    notifyListeners();
  }

  void clearGuideRating(String guideId) {
    if (_userGuideRatings.remove(guideId) != null) {
      notifyListeners();
    }
  }

  int? userShopRating(String shopId) => _userShopRatings[shopId];

  ({double rating, int reviewCount}) shopRatingSummary(LocalRepairShop shop) {
    final userStars = _userShopRatings[shop.id];
    if (userStars == null) {
      return (rating: shop.rating, reviewCount: shop.reviewCount);
    }
    final count = shop.reviewCount + 1;
    final avg = ((shop.rating * shop.reviewCount) + userStars) / count;
    return (rating: avg, reviewCount: count);
  }

  void rateShop(String shopId, int stars) {
    _userShopRatings[shopId] = stars.clamp(1, 5);
    notifyListeners();
  }

  int guideLikeCount(String guideId) {
    final base = _baseGuideLikes[guideId] ?? 0;
    return base + (_likedGuideIds.contains(guideId) ? 1 : 0);
  }

  void toggleLikeGuide(String guideId) {
    if (_likedGuideIds.contains(guideId)) {
      _likedGuideIds.remove(guideId);
    } else {
      _likedGuideIds.add(guideId);
    }
    notifyListeners();
  }

  List<GuideComment> commentsForGuide(String guideId) {
    return List.unmodifiable(_commentsByGuide[guideId] ?? const []);
  }

  int totalCommentCountForGuide(String guideId) {
    final list = _commentsByGuide[guideId];
    if (list == null) return 0;
    return list.fold(0, (sum, c) => sum + 1 + c.replies.length);
  }

  String get _activeAuthorName {
    final name = _userProfile?.name.trim() ?? '';
    return name.isNotEmpty ? name : 'Home Maintainer';
  }

  void addComment(String guideId, String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    _customCounter += 1;
    final list = _commentsByGuide.putIfAbsent(guideId, () => []);
    list.insert(
      0,
      GuideComment(
        id: 'cmt-user-$_customCounter',
        guideId: guideId,
        authorName: _activeAuthorName,
        text: clean,
        createdAt: DateTime.now(),
        isOwn: true,
      ),
    );
    notifyListeners();
  }

  void deleteComment(String guideId, String commentId) {
    final list = _commentsByGuide[guideId];
    if (list == null) return;
    list.removeWhere((c) => c.id == commentId);
    notifyListeners();
  }

  void toggleCommentLike(String guideId, String commentId) {
    final list = _commentsByGuide[guideId];
    if (list == null) return;
    final idx = list.indexWhere((c) => c.id == commentId);
    if (idx == -1) return;
    final current = list[idx];
    final nextLiked = !current.isLikedByMe;
    list[idx] = current.copyWith(
      isLikedByMe: nextLiked,
      likeCount: (current.likeCount + (nextLiked ? 1 : -1)).clamp(0, 99999),
    );
    notifyListeners();
  }

  void addReply(String guideId, String commentId, String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final list = _commentsByGuide[guideId];
    if (list == null) return;
    final idx = list.indexWhere((c) => c.id == commentId);
    if (idx == -1) return;
    _customCounter += 1;
    final current = list[idx];
    final reply = CommentReply(
      id: 'rep-user-$_customCounter',
      authorName: _activeAuthorName,
      text: clean,
      createdAt: DateTime.now(),
      isOwn: true,
    );
    list[idx] = current.copyWith(replies: [...current.replies, reply]);
    notifyListeners();
  }

  void toggleReplyLike(String guideId, String commentId, String replyId) {
    final list = _commentsByGuide[guideId];
    if (list == null) return;
    final idx = list.indexWhere((c) => c.id == commentId);
    if (idx == -1) return;
    final current = list[idx];
    final updatedReplies = current.replies.map((reply) {
      if (reply.id != replyId) return reply;
      final nextLiked = !reply.isLikedByMe;
      return reply.copyWith(
        isLikedByMe: nextLiked,
        likeCount: (reply.likeCount + (nextLiked ? 1 : -1)).clamp(0, 99999),
      );
    }).toList();
    list[idx] = current.copyWith(replies: updatedReplies);
    notifyListeners();
  }

  void toggleFavoriteShop(String shopId) {
    if (_favoriteShopIds.contains(shopId)) {
      _favoriteShopIds.remove(shopId);
    } else {
      _favoriteShopIds.add(shopId);
    }
    notifyListeners();
  }

  Set<String> completedStepsFor(String recommendationId) {
    return Set.unmodifiable(_completedStepsByGuide[recommendationId] ?? {});
  }

  Set<String> checkedToolsFor(String recommendationId) {
    return Set.unmodifiable(_checkedToolsByGuide[recommendationId] ?? {});
  }

  double stepProgressFor(RepairRecommendation rec) {
    if (rec.steps.isEmpty) return 0;
    final done = _completedStepsByGuide[rec.id]?.length ?? 0;
    return (done / rec.steps.length).clamp(0.0, 1.0);
  }

  List<LocalRepairShop> get filteredLocalRepairs {
    final cached = _cachedFilteredLocalRepairs;
    if (cached != null) return cached;
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _localRepairs.where((shop) {
      if (_searchRadiusKm != null && shop.distanceKm > _searchRadiusKm!) {
        return false;
      }
      if (_categoryFilter != null &&
          !shop.categoryIds.contains(_categoryFilter)) {
        return false;
      }
      if (query.isEmpty) return true;
      return shop.name.toLowerCase().contains(query) ||
          shop.specialty.toLowerCase().contains(query) ||
          shop.neighborhood.toLowerCase().contains(query);
    }).toList();
    final unmodifiable = List<LocalRepairShop>.unmodifiable(filtered);
    _cachedFilteredLocalRepairs = unmodifiable;
    return unmodifiable;
  }

  List<LocalRepairShop> _recalculateShopDistances(
    List<LocalRepairShop> shops,
    LocationSnapshot origin,
  ) {
    final updated = shops.map((shop) {
      if (shop.latitude == null || shop.longitude == null) return shop;
      final km = GeoUtils.distanceKm(
        lat1: origin.latitude,
        lng1: origin.longitude,
        lat2: shop.latitude!,
        lng2: shop.longitude!,
      );
      return shop.copyWith(distanceKm: km);
    }).toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return updated;
  }

  Future<LocationLookupResult> detectDeviceLocation() async {
    _isDetectingLocation = true;
    notifyListeners();

    final result = await _locationService.getCurrentLocation();
    if (result.succeeded && result.location != null) {
      _currentLocation = result.location!;
      _localRepairs = _recalculateShopDistances(
        _localRepairs,
        _currentLocation,
      );
    }
    _locationStatusNote = result.message;
    _isDetectingLocation = false;
    notifyListeners();
    return result;
  }

  void selectLocationPreset(LocationSnapshot preset) {
    _currentLocation = preset;
    _locationStatusNote = 'Showing repair shops near ${preset.label}.';
    _localRepairs = _recalculateShopDistances(_localRepairs, _currentLocation);
    notifyListeners();
  }

  void setSearchRadiusKm(double? radiusKm) {
    if (_searchRadiusKm == radiusKm) return;
    _searchRadiusKm = radiusKm;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String? topicId) {
    if (_categoryFilter == topicId) return;
    _categoryFilter = topicId;
    notifyListeners();
  }

  void setDifficultyFilter(RepairDifficulty? difficulty) {
    if (_difficultyFilter == difficulty) return;
    _difficultyFilter = difficulty;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _categoryFilter = null;
    _difficultyFilter = null;
    notifyListeners();
  }

  void toggleStep(RepairRecommendation rec, String stepId) {
    final steps = _completedStepsByGuide.putIfAbsent(rec.id, () => <String>{});
    if (steps.contains(stepId)) {
      steps.remove(stepId);
    } else {
      steps.add(stepId);
    }

    final existing = recordForRecommendation(rec.id);
    if (steps.isNotEmpty && existing == null) {
      _workRecords.add(
        WorkRecord(
          id: 'wrk-${rec.id}',
          recommendationId: rec.id,
          topicId: rec.topicId,
          title: rec.title,
          status: steps.length == rec.steps.length
              ? RepairStatus.completed
              : RepairStatus.inProgress,
          durationMinutes: rec.estimatedMinutes,
          costSaved: rec.estimatedSavings,
          updatedAt: DateTime.now(),
        ),
      );
    } else if (existing != null && steps.isNotEmpty && steps.length < rec.steps.length) {
      if (existing.status == RepairStatus.saved) {
        _replaceRecord(
          existing.copyWith(
            status: RepairStatus.inProgress,
            updatedAt: DateTime.now(),
          ),
        );
      }
    }
    notifyListeners();
  }

  void toggleTool(String recommendationId, String toolName) {
    final tools = _checkedToolsByGuide.putIfAbsent(recommendationId, () => <String>{});
    if (tools.contains(toolName)) {
      tools.remove(toolName);
    } else {
      tools.add(toolName);
    }
    notifyListeners();
  }

  void toggleSaveRecommendation(RepairRecommendation rec) {
    final existing = recordForRecommendation(rec.id);
    if (_favoriteGuideIds.contains(rec.id)) {
      _favoriteGuideIds.remove(rec.id);
      if (existing != null && existing.status == RepairStatus.saved) {
        _workRecords.removeWhere((r) => r.id == existing.id);
      }
    } else {
      _favoriteGuideIds.add(rec.id);
      if (existing == null) {
        _workRecords.add(
          WorkRecord(
            id: 'wrk-${rec.id}',
            recommendationId: rec.id,
            topicId: rec.topicId,
            title: rec.title,
            status: RepairStatus.saved,
            durationMinutes: rec.estimatedMinutes,
            costSaved: rec.estimatedSavings,
            updatedAt: DateTime.now(),
          ),
        );
      }
    }
    notifyListeners();
  }

  void startRepair(RepairRecommendation rec) {
    final existing = recordForRecommendation(rec.id);
    if (existing == null) {
      _workRecords.add(
        WorkRecord(
          id: 'wrk-${rec.id}',
          recommendationId: rec.id,
          topicId: rec.topicId,
          title: rec.title,
          status: RepairStatus.inProgress,
          durationMinutes: rec.estimatedMinutes,
          costSaved: rec.estimatedSavings,
          updatedAt: DateTime.now(),
        ),
      );
    } else {
      _replaceRecord(
        existing.copyWith(
          status: RepairStatus.inProgress,
          updatedAt: DateTime.now(),
        ),
      );
    }
    notifyListeners();
  }

  void completeRepair(
    RepairRecommendation rec, {
    int? durationMinutes,
    String notes = '',
  }) {
    _completedStepsByGuide[rec.id] = rec.steps.map((s) => s.id).toSet();
    final existing = recordForRecommendation(rec.id);
    final updatedNotes = notes.trim().isNotEmpty
        ? notes.trim()
        : (existing?.notes ?? 'Completed using the Mendora step-by-step guide.');

    if (existing == null) {
      _workRecords.add(
        WorkRecord(
          id: 'wrk-${rec.id}',
          recommendationId: rec.id,
          topicId: rec.topicId,
          title: rec.title,
          status: RepairStatus.completed,
          durationMinutes: durationMinutes ?? rec.estimatedMinutes,
          costSaved: rec.estimatedSavings,
          updatedAt: DateTime.now(),
          notes: updatedNotes,
        ),
      );
    } else {
      _replaceRecord(
        existing.copyWith(
          status: RepairStatus.completed,
          durationMinutes: durationMinutes ?? existing.durationMinutes,
          updatedAt: DateTime.now(),
          notes: updatedNotes,
        ),
      );
    }
    notifyListeners();
  }

  void addCustomWork({
    required String title,
    required String topicId,
    required RepairStatus status,
    required int durationMinutes,
    required double costSaved,
    String notes = '',
  }) {
    _customCounter += 1;
    _workRecords.add(
      WorkRecord(
        id: 'wrk-custom-$_customCounter',
        topicId: topicId,
        title: title.trim(),
        status: status,
        durationMinutes: durationMinutes,
        costSaved: costSaved,
        updatedAt: DateTime.now(),
        notes: notes.trim(),
        isCustom: true,
      ),
    );
    notifyListeners();
  }

  void updateWorkRecord(WorkRecord updated) {
    _replaceRecord(updated.copyWith(updatedAt: DateTime.now()));
    notifyListeners();
  }

  void updateWorkStatus(String recordId, RepairStatus status) {
    final index = _workRecords.indexWhere((r) => r.id == recordId);
    if (index == -1) return;
    final current = _workRecords[index];
    _workRecords[index] = current.copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );
    final recId = current.recommendationId;
    if (recId != null && status == RepairStatus.completed) {
      final rec = recommendationById(recId);
      if (rec != null) {
        _completedStepsByGuide[recId] = rec.steps.map((s) => s.id).toSet();
      }
    }
    notifyListeners();
  }

  void deleteWorkRecord(String recordId) {
    final existingIndex = _workRecords.indexWhere((r) => r.id == recordId);
    if (existingIndex == -1) return;
    final removed = _workRecords.removeAt(existingIndex);
    if (removed.recommendationId != null) {
      _completedStepsByGuide.remove(removed.recommendationId);
    }
    notifyListeners();
  }

  void toggleDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
  }

  void toggleSafetyReminders(bool value) {
    if (_safetyRemindersEnabled == value) return;
    _safetyRemindersEnabled = value;
    notifyListeners();
  }

  void completeOnboarding() {
    if (_hasCompletedOnboarding) return;
    _hasCompletedOnboarding = true;
    notifyListeners();
  }

  void registerUser({
    required String name,
    required String email,
    required String phone,
  }) {
    _userProfile = UserProfile(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      createdAt: DateTime.now(),
    );
    _hasCompletedOnboarding = true;
    notifyListeners();
  }

  void signOut() {
    if (_userProfile == null) return;
    _userProfile = null;
    notifyListeners();
  }

  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final result = await _authService.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (result.success && result.user != null) {
      _userProfile = result.user;
      _hasCompletedOnboarding = true;
      notifyListeners();
    }
    return result;
  }

  Future<AuthResult> registerWithAuth({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final result = await _authService.registerWithEmailAndPassword(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
    if (result.success && result.user != null) {
      _userProfile = result.user;
      _hasCompletedOnboarding = true;
      notifyListeners();
    }
    return result;
  }

  Future<AuthResult> sendPasswordReset(String email) {
    return _authService.sendPasswordResetEmail(email);
  }

  bool verifyPasswordResetCode({
    required String email,
    required String code,
  }) {
    return _authService.verifyResetCode(email: email, code: code);
  }

  Future<AuthResult> completePasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return _authService.completePasswordReset(
      email: email,
      code: code,
      newPassword: newPassword,
    );
  }

  Future<void> signOutUser() async {
    await _authService.signOut();
    _userProfile = null;
    notifyListeners();
  }

  void updateUserProfile({
    required String name,
    required String email,
    required String phone,
    String bio = '',
    String location = '',
    String? avatarPath,
    bool clearAvatarPath = false,
    String? avatarPresetId,
    bool clearAvatarPresetId = false,
  }) {
    final existing = _userProfile;
    if (existing == null) {
      _userProfile = UserProfile(
        name: name.trim(),
        email: email.trim().toLowerCase(),
        phone: phone.trim(),
        bio: bio.trim(),
        location: location.trim(),
        avatarPath: clearAvatarPath ? null : avatarPath,
        avatarPresetId: clearAvatarPresetId ? null : avatarPresetId,
        createdAt: DateTime.now(),
      );
    } else {
      _userProfile = existing.copyWith(
        name: name.trim(),
        email: email.trim().toLowerCase(),
        phone: phone.trim(),
        bio: bio.trim(),
        location: location.trim(),
        avatarPath: avatarPath,
        clearAvatarPath: clearAvatarPath,
        avatarPresetId: avatarPresetId,
        clearAvatarPresetId: clearAvatarPresetId,
      );
    }
    notifyListeners();
  }

  Future<void> loadLocalRepairs() async {
    _isLoadingLocalRepairs = true;
    notifyListeners();

    final response = await _localRepairService.fetchLocalRepairs();
    _localRepairs = _recalculateShopDistances(response.shops, _currentLocation);
    _isLocalRepairsFromFirebase = response.isFromFirebase;
    _localRepairsStatusNote = response.statusNote;
    _isLoadingLocalRepairs = false;
    notifyListeners();
  }

  Future<bool> submitLocalRepairShop({
    required String name,
    required List<String> categoryIds,
    required String specialty,
    required String address,
    required String neighborhood,
    required String phone,
    required String hours,
    required double rating,
    required String priceRange,
    required double distanceKm,
    bool isOpenNow = true,
  }) async {
    _customCounter += 1;
    final draft = LocalRepairShop(
      id: 'shop-user-$_customCounter',
      name: name.trim(),
      categoryIds: categoryIds,
      specialty: specialty.trim(),
      address: address.trim(),
      neighborhood: neighborhood.trim(),
      distanceKm: distanceKm,
      rating: rating,
      reviewCount: 1,
      phone: phone.trim(),
      hours: hours.trim().isEmpty ? 'Call for hours' : hours.trim(),
      isOpenNow: isOpenNow,
      isVerified: false,
      priceRange: priceRange,
    );

    final result = await _localRepairService.submitLocalRepair(draft);
    _localRepairs = [result.shop, ..._localRepairs];
    if (result.savedToFirebase) {
      _isLocalRepairsFromFirebase = true;
      _localRepairsStatusNote =
          'Live recommendations synced with Cloud Firestore.';
    }
    notifyListeners();
    return result.savedToFirebase;
  }

  RepairRecommendation submitRepairGuide({
    required String topicId,
    required String title,
    required String summary,
    required RepairDifficulty difficulty,
    required SafetyLevel safetyLevel,
    required int estimatedMinutes,
    required double estimatedSavings,
    required List<String> tools,
    required List<String> stepInstructions,
    String safetyNote = 'Follow standard precautions before starting.',
  }) {
    _customCounter += 1;
    final steps = [
      for (var i = 0; i < stepInstructions.length; i++)
        RepairStep(
          id: 'u-step-${i + 1}',
          title: 'Step ${i + 1}',
          instruction: stepInstructions[i].trim(),
          estimatedMinutes: (estimatedMinutes / stepInstructions.length)
              .round()
              .clamp(2, 60),
        ),
    ];

    final guide = RepairRecommendation(
      id: 'rec-user-$_customCounter',
      topicId: topicId,
      title: title.trim(),
      summary: summary.trim(),
      difficulty: difficulty,
      safetyLevel: safetyLevel,
      estimatedMinutes: estimatedMinutes,
      estimatedSavings: estimatedSavings,
      priorityScore: 88,
      safetyNotes: [safetyNote.trim()],
      tools: tools.isEmpty ? ['Basic hand tools'] : tools,
      materials: const ['As needed per repair'],
      steps: steps,
      tags: ['community', topicId],
    );

    _recommendations.insert(0, guide);
    notifyListeners();
    return guide;
  }

  List<RepairTutorial> get tutorials =>
      List.unmodifiable(TutorialSeedData.tutorials);

  bool isLessonCompleted(String tutorialId, String lessonId) {
    return _completedLessonsByTutorial[tutorialId]?.contains(lessonId) ?? false;
  }

  double tutorialProgress(RepairTutorial tutorial) {
    if (tutorial.lessons.isEmpty) return 0;
    final done = _completedLessonsByTutorial[tutorial.id]?.length ?? 0;
    return (done / tutorial.lessons.length).clamp(0.0, 1.0);
  }

  int get totalCompletedLessons => _completedLessonsByTutorial.values
      .fold(0, (sum, set) => sum + set.length);

  int get totalAvailableLessons => TutorialSeedData.tutorials
      .fold(0, (sum, t) => sum + t.lessons.length);

  int get completedTutorialsCount => TutorialSeedData.tutorials
      .where((t) => tutorialProgress(t) >= 1.0)
      .length;

  int? quizScoreForTutorial(String tutorialId) =>
      _quizScoresByTutorial[tutorialId];

  int get totalQuizPoints =>
      _quizScoresByTutorial.values.fold(0, (sum, score) => sum + score);

  int get totalXp =>
      (completedCount * 40) +
      (totalCompletedLessons * 20) +
      (totalQuizPoints * 15);

  ({String rank, String nextRank, int xpIntoRank, int rankTarget, double progress})
      get skillRankSummary {
    final xp = totalXp;
    if (xp < 120) {
      return (
        rank: 'Apprentice',
        nextRank: 'Fixer',
        xpIntoRank: xp,
        rankTarget: 120,
        progress: (xp / 120).clamp(0.0, 1.0),
      );
    }
    if (xp < 280) {
      return (
        rank: 'Fixer',
        nextRank: 'Craftsman',
        xpIntoRank: xp - 120,
        rankTarget: 160,
        progress: ((xp - 120) / 160).clamp(0.0, 1.0),
      );
    }
    if (xp < 480) {
      return (
        rank: 'Craftsman',
        nextRank: 'Master Technician',
        xpIntoRank: xp - 280,
        rankTarget: 200,
        progress: ((xp - 280) / 200).clamp(0.0, 1.0),
      );
    }
    return (
      rank: 'Master Technician',
      nextRank: 'Max Rank',
      xpIntoRank: xp - 480,
      rankTarget: 1,
      progress: 1.0,
    );
  }

  ({
    int guidesDone,
    int guidesTotal,
    int lessonsDone,
    int lessonsTotal,
    bool isMastered,
    double progress,
  }) topicMastery(String topicId) {
    final guides = recommendationsForTopic(topicId);
    final guidesDone = guides
        .where(
          (g) => statusForRecommendation(g.id) == RepairStatus.completed,
        )
        .length;

    final topicTutorials =
        TutorialSeedData.tutorials.where((t) => t.topicId == topicId).toList();
    final lessonsTotal =
        topicTutorials.fold(0, (sum, t) => sum + t.lessons.length);
    final lessonsDone = topicTutorials.fold(
      0,
      (sum, t) => sum + (_completedLessonsByTutorial[t.id]?.length ?? 0),
    );

    final totalUnits = guides.length + lessonsTotal;
    final doneUnits = guidesDone + lessonsDone;
    final progress = totalUnits == 0 ? 0.0 : (doneUnits / totalUnits).clamp(0.0, 1.0);
    final isMastered = totalUnits > 0 && doneUnits >= totalUnits;

    return (
      guidesDone: guidesDone,
      guidesTotal: guides.length,
      lessonsDone: lessonsDone,
      lessonsTotal: lessonsTotal,
      isMastered: isMastered,
      progress: progress,
    );
  }

  int get completedTopicCount => _topics.where((t) {
        final m = topicMastery(t.id);
        return m.guidesDone > 0 || m.lessonsDone > 0;
      }).length;

  int get masteredTopicCount =>
      _topics.where((t) => topicMastery(t.id).isMastered).length;

  void _seedNotifications() {
    final now = DateTime.now();
    _notifications
      ..clear()
      ..addAll([
        AppNotification(
          id: 'ntf-101',
          title: 'New Mobile Guide Available',
          body:
              'Learn how to clean USB-C charging ports safely without damaging gold pins.',
          type: NotificationType.repairTip,
          timestamp: now.subtract(const Duration(minutes: 45)),
          targetGuideId: 'rec-mobile-charging-port',
        ),
        AppNotification(
          id: 'ntf-102',
          title: 'Reply on Your Repair Thread',
          body:
              'Daniel Brooks replied to a comment on “Clean Charging Port & Speaker Mesh”.',
          type: NotificationType.community,
          timestamp: now.subtract(const Duration(hours: 3)),
          targetGuideId: 'rec-mobile-charging-port',
        ),
        AppNotification(
          id: 'ntf-103',
          title: 'Local Shop Verified Nearby',
          body:
              'BlueLine Mobile & Tech Lab is open until 7:30 PM with a 4.9★ rating.',
          type: NotificationType.shopUpdate,
          timestamp: now.subtract(const Duration(days: 1)),
          isRead: true,
        ),
        AppNotification(
          id: 'ntf-104',
          title: 'Maintenance Reminder',
          body:
              'Your faucet cartridge repair is in progress — resume anytime to log it complete.',
          type: NotificationType.reminder,
          timestamp: now.subtract(const Duration(days: 2)),
          targetGuideId: 'rec-leaky-faucet',
          isRead: true,
        ),
      ]);
  }

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  bool get pushNotificationsEnabled => _pushNotificationsEnabled;

  bool get isFirebaseMessagingReady =>
      _notificationService.isFirebaseMessagingReady;

  bool get isFirestoreReady => _cloudSyncService.isFirestoreReady;
  bool get isFirebaseStorageReady => _storageService.isFirebaseStorageReady;
  bool get isSyncingCloud => _isSyncingCloud;
  DateTime? get lastCloudSyncAt => _lastCloudSyncAt;

  String get _syncUserId =>
      _userProfile?.email.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_') ?? 'guest';

  Future<bool> syncAllToCloud() async {
    _isSyncingCloud = true;
    notifyListeners();

    var syncedAny = false;
    final user = _userProfile;
    if (user != null) {
      if (user.avatarPath != null && user.avatarUrl == null) {
        final upload = await _storageService.uploadProfileAvatar(
          userId: _syncUserId,
          localFilePath: user.avatarPath!,
        );
        if (upload.uploadedToFirebase && upload.downloadUrl != null) {
          _userProfile = user.copyWith(avatarUrl: upload.downloadUrl);
          syncedAny = true;
        }
      }
      if (await _cloudSyncService.syncUserProfile(_syncUserId, _userProfile!)) {
        syncedAny = true;
      }
    }

    if (await _cloudSyncService.syncFavorites(
      userId: _syncUserId,
      guideIds: _favoriteGuideIds.toList(),
      shopIds: _favoriteShopIds.toList(),
    )) {
      syncedAny = true;
    }

    final completedMap = {
      for (final entry in _completedLessonsByTutorial.entries)
        entry.key: entry.value.toList(),
    };
    if (await _cloudSyncService.syncLearningProgress(
      userId: _syncUserId,
      completedLessons: completedMap,
      quizScores: Map.of(_quizScoresByTutorial),
      totalXp: totalXp,
    )) {
      syncedAny = true;
    }

    if (syncedAny) {
      _lastCloudSyncAt = DateTime.now();
    }
    _isSyncingCloud = false;
    notifyListeners();
    return syncedAny;
  }

  UserRole get currentRole => _userProfile?.role ?? UserRole.user;

  bool get canAccessAdminPanel => currentRole.canAccessAdminPanel;

  bool get isAdminLockedOut => _authService.isAdminLockedOut;

  int get adminFailedAttempts => _authService.adminFailedAttempts;

  void _seedManagedUsers() {
    _managedUsers
      ..clear()
      ..addAll(const [
        ManagedUser(
          id: 'usr-1',
          name: 'Elena Vance',
          email: 'admin@mendora.app',
          role: UserRole.admin,
          fixesCompleted: 28,
          isActive: true,
          joinedLabel: 'Jan 2026',
        ),
        ManagedUser(
          id: 'usr-2',
          name: 'Priya Nair',
          email: 'priya.nair@mendora.app',
          role: UserRole.moderator,
          fixesCompleted: 19,
          isActive: true,
          joinedLabel: 'Mar 2026',
        ),
        ManagedUser(
          id: 'usr-3',
          name: 'Alex Morgan',
          email: 'demo@mendora.app',
          role: UserRole.user,
          fixesCompleted: 11,
          isActive: true,
          joinedLabel: 'May 2026',
        ),
        ManagedUser(
          id: 'usr-4',
          name: 'Marcus Chen',
          email: 'marcus.c@example.com',
          role: UserRole.user,
          fixesCompleted: 7,
          isActive: true,
          joinedLabel: 'Jul 2026',
        ),
        ManagedUser(
          id: 'usr-5',
          name: 'Sofia Alvarez',
          email: 'sofia.a@example.com',
          role: UserRole.user,
          fixesCompleted: 14,
          isActive: true,
          joinedLabel: 'Aug 2026',
        ),
        ManagedUser(
          id: 'usr-6',
          name: 'Jordan Brooks',
          email: 'jordan.b@example.com',
          role: UserRole.user,
          fixesCompleted: 3,
          isActive: false,
          joinedLabel: 'Oct 2026',
        ),
      ]);
  }

  List<ManagedUser> get managedUsers => List.unmodifiable(_managedUsers);

  int get totalUsersCount => _managedUsers.length;
  int get activeUsersCount => _managedUsers.where((u) => u.isActive).length;
  int get suspendedUsersCount => _managedUsers.where((u) => !u.isActive).length;
  int get moderatorAndAdminCount => _managedUsers
      .where((u) => u.role == UserRole.admin || u.role == UserRole.moderator)
      .length;

  int get verifiedShopsCount => _localRepairs.where((s) => s.isVerified).length;
  int get unverifiedShopsCount =>
      _localRepairs.where((s) => !s.isVerified).length;

  double get averageGuideRatingAll {
    if (_recommendations.isEmpty) return 0;
    final sum = _recommendations.fold(
      0.0,
      (acc, r) => acc + guideAverageRating(r.id),
    );
    return sum / _recommendations.length;
  }

  int get totalCommunityLikes => _recommendations.fold(
        0,
        (acc, r) => acc + guideLikeCount(r.id),
      );

  int get totalCommunityComments => _recommendations.fold(
        0,
        (acc, r) => acc + totalCommentCountForGuide(r.id),
      );

  Map<RepairDifficulty, int> get recommendationsByDifficulty {
    return {
      for (final d in RepairDifficulty.values)
        d: _recommendations.where((r) => r.difficulty == d).length,
    };
  }

  List<({String label, int guides, int shops})> get recommendationsByCategory {
    return _topics.map((topic) {
      final guideCount =
          _recommendations.where((r) => r.topicId == topic.id).length;
      final shopCount = _localRepairs
          .where((s) => s.categoryIds.contains(topic.id))
          .length;
      return (label: topic.name, guides: guideCount, shops: shopCount);
    }).toList();
  }

  bool toggleManagedUserActive(String userId) {
    if (!currentRole.canManageCatalog) return false;
    final idx = _managedUsers.indexWhere((u) => u.id == userId);
    if (idx == -1) return false;
    final target = _managedUsers[idx];
    final nextActive = !target.isActive;
    _managedUsers[idx] = target.copyWith(isActive: nextActive);
    _logAudit(
      '${nextActive ? 'Reactivated' : 'Suspended'} user ${target.email}',
      isWarning: !nextActive,
    );
    notifyListeners();
    return true;
  }

  bool updateManagedUserRole(String userId, UserRole newRole) {
    if (!currentRole.canManageCatalog) return false;
    final idx = _managedUsers.indexWhere((u) => u.id == userId);
    if (idx == -1) return false;
    final target = _managedUsers[idx];
    _managedUsers[idx] = target.copyWith(role: newRole);
    _logAudit('Changed role for ${target.email} to ${newRole.label}');
    notifyListeners();
    return true;
  }

  List<AdminAuditEvent> get auditLog => List.unmodifiable(_auditLog);

  void _logAudit(String action, {String? actorEmail, bool isWarning = false}) {
    _customCounter += 1;
    _auditLog.insert(
      0,
      AdminAuditEvent(
        id: 'aud-$_customCounter',
        actorEmail: actorEmail ?? _userProfile?.email ?? 'anonymous',
        action: action,
        timestamp: DateTime.now(),
        isWarning: isWarning,
      ),
    );
  }

  Future<AuthResult> signInAsAdmin({
    required String email,
    required String password,
    required String securityPin,
  }) async {
    final result = await _authService.signInAsAdmin(
      email: email,
      password: password,
      securityPin: securityPin,
    );
    if (result.success && result.user != null) {
      _userProfile = result.user;
      _hasCompletedOnboarding = true;
      _logAudit(
        'Signed in to Admin Portal as ${result.user!.role.label}',
        actorEmail: result.user!.email,
      );
      notifyListeners();
    } else {
      _logAudit(
        'Failed Admin Portal sign-in attempt',
        actorEmail: email.trim().toLowerCase(),
        isWarning: true,
      );
      notifyListeners();
    }
    return result;
  }

  bool toggleShopVerification(String shopId) {
    if (!currentRole.canVerifyShops) return false;
    final idx = _localRepairs.indexWhere((s) => s.id == shopId);
    if (idx == -1) return false;
    final shop = _localRepairs[idx];
    final nextVerified = !shop.isVerified;
    _localRepairs[idx] = shop.copyWith(isVerified: nextVerified);
    _logAudit(
      '${nextVerified ? 'Verified' : 'Unverified'} shop "${shop.name}"',
    );
    notifyListeners();
    return true;
  }

  bool removeGuideFromCatalog(String guideId) {
    if (!currentRole.canManageCatalog) return false;
    final idx = _recommendations.indexWhere((r) => r.id == guideId);
    if (idx == -1) return false;
    final removed = _recommendations.removeAt(idx);
    _logAudit('Removed guide "${removed.title}" from catalog');
    notifyListeners();
    return true;
  }

  String? get fcmTokenPreview => _notificationService.fcmToken;

  void togglePushNotifications(bool enabled) {
    if (_pushNotificationsEnabled == enabled) return;
    _pushNotificationsEnabled = enabled;
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1 || _notifications[idx].isRead) return;
    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    var changed = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void deleteNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  void simulateIncomingNotification() {
    if (!_pushNotificationsEnabled) return;
    _customCounter += 1;
    _notifications.insert(
      0,
      AppNotification(
        id: 'ntf-live-$_customCounter',
        title: 'Live Repair Alert',
        body:
            'Seasonal tip: Inspect your vehicle tire pressure and laptop fan vents this week.',
        type: NotificationType.repairTip,
        timestamp: DateTime.now(),
        targetGuideId: 'rec-vehicle-fluids-tires',
      ),
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _notificationSub?.cancel();
    super.dispose();
  }

  void toggleLesson(String tutorialId, String lessonId) {
    final set =
        _completedLessonsByTutorial.putIfAbsent(tutorialId, () => <String>{});
    if (set.contains(lessonId)) {
      set.remove(lessonId);
    } else {
      set.add(lessonId);
    }
    notifyListeners();
  }

  void recordQuizScore(String tutorialId, int score) {
    _quizScoresByTutorial[tutorialId] = score;
    notifyListeners();
  }

  void setExperienceLevel(ExperienceLevel level) {
    if (_experienceLevel == level) return;
    _experienceLevel = level;
    notifyListeners();
  }

  void resetProgress() {
    _searchQuery = '';
    _categoryFilter = null;
    _difficultyFilter = null;
    _loadInitialData();
    notifyListeners();
  }

  void _replaceRecord(WorkRecord record) {
    final index = _workRecords.indexWhere((r) => r.id == record.id);
    if (index != -1) {
      _workRecords[index] = record;
    }
  }
}
