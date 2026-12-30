import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/guide_comment.dart';
import '../models/repair_recommendation.dart';
import '../models/user_profile.dart';
import '../models/work_record.dart';

class CloudSyncStatus {
  const CloudSyncStatus({
    required this.isConnected,
    this.lastSyncedAt,
    required this.message,
  });

  final bool isConnected;
  final DateTime? lastSyncedAt;
  final String message;
}

abstract class CloudSyncService {
  bool get isFirestoreReady;

  Future<bool> syncUserProfile(String userId, UserProfile profile);
  Future<bool> syncWorkRecord(String userId, WorkRecord record);
  Future<bool> deleteWorkRecord(String userId, String recordId);
  Future<bool> syncFavorites({
    required String userId,
    required List<String> guideIds,
    required List<String> shopIds,
  });
  Future<bool> syncGuideRating({
    required String userId,
    required String guideId,
    required int stars,
  });
  Future<bool> syncGuideComment(GuideComment comment);
  Future<bool> syncLearningProgress({
    required String userId,
    required Map<String, List<String>> completedLessons,
    required Map<String, int> quizScores,
    required int totalXp,
  });
  Future<bool> syncSubmittedGuide(RepairRecommendation guide);
}

/// Connects Mendora's profile, work log, favorites, ratings, comments,
/// learning progress, and user-submitted guides to Cloud Firestore.
class FirestoreCloudSyncService implements CloudSyncService {
  const FirestoreCloudSyncService();

  @override
  bool get isFirestoreReady => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  @override
  Future<bool> syncUserProfile(String userId, UserProfile profile) async {
    if (!isFirestoreReady) return false;
    try {
      await _db.collection('users').doc(userId).set({
        'name': profile.name,
        'email': profile.email,
        'phone': profile.phone,
        'role': profile.role.name,
        'bio': profile.bio,
        'location': profile.location,
        if (profile.avatarUrl != null) 'avatarUrl': profile.avatarUrl,
        if (profile.avatarPresetId != null)
          'avatarPresetId': profile.avatarPresetId,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> syncWorkRecord(String userId, WorkRecord record) async {
    if (!isFirestoreReady) return false;
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('work_records')
          .doc(record.id)
          .set({
        'recommendationId': record.recommendationId,
        'topicId': record.topicId,
        'title': record.title,
        'status': record.status.name,
        'durationMinutes': record.durationMinutes,
        'costSaved': record.costSaved,
        'notes': record.notes,
        'isCustom': record.isCustom,
        'updatedAt': Timestamp.fromDate(record.updatedAt),
      }, SetOptions(merge: true));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> deleteWorkRecord(String userId, String recordId) async {
    if (!isFirestoreReady) return false;
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('work_records')
          .doc(recordId)
          .delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> syncFavorites({
    required String userId,
    required List<String> guideIds,
    required List<String> shopIds,
  }) async {
    if (!isFirestoreReady) return false;
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .doc('state')
          .set({
        'guideIds': guideIds,
        'shopIds': shopIds,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> syncGuideRating({
    required String userId,
    required String guideId,
    required int stars,
  }) async {
    if (!isFirestoreReady) return false;
    try {
      await _db
          .collection('guides')
          .doc(guideId)
          .collection('ratings')
          .doc(userId)
          .set({
        'stars': stars,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> syncGuideComment(GuideComment comment) async {
    if (!isFirestoreReady) return false;
    try {
      await _db
          .collection('guides')
          .doc(comment.guideId)
          .collection('comments')
          .doc(comment.id)
          .set({
        'authorName': comment.authorName,
        'text': comment.text,
        'likeCount': comment.likeCount,
        'createdAt': Timestamp.fromDate(comment.createdAt),
        'replies': comment.replies
            .map((r) => {
                  'id': r.id,
                  'authorName': r.authorName,
                  'text': r.text,
                  'likeCount': r.likeCount,
                  'createdAt': Timestamp.fromDate(r.createdAt),
                })
            .toList(),
      }, SetOptions(merge: true));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> syncLearningProgress({
    required String userId,
    required Map<String, List<String>> completedLessons,
    required Map<String, int> quizScores,
    required int totalXp,
  }) async {
    if (!isFirestoreReady) return false;
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('learning')
          .doc('progress')
          .set({
        'completedLessons': completedLessons,
        'quizScores': quizScores,
        'totalXp': totalXp,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> syncSubmittedGuide(RepairRecommendation guide) async {
    if (!isFirestoreReady) return false;
    try {
      await _db.collection('recommendations').doc(guide.id).set({
        'topicId': guide.topicId,
        'title': guide.title,
        'summary': guide.summary,
        'difficulty': guide.difficulty.name,
        'safetyLevel': guide.safetyLevel.name,
        'estimatedMinutes': guide.estimatedMinutes,
        'estimatedSavings': guide.estimatedSavings,
        'tools': guide.tools,
        'safetyNotes': guide.safetyNotes,
        'steps': guide.steps
            .map((s) => {
                  'id': s.id,
                  'title': s.title,
                  'instruction': s.instruction,
                })
            .toList(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (_) {
      return false;
    }
  }
}
