import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/mood_model.dart';
import '../firebase_config.dart';

class MoodService {
  static final MoodService _instance = MoodService._internal();
  factory MoodService() => _instance;
  MoodService._internal();

  final FirebaseFirestore _firestore = FirebaseConfig.firestore;

  // Get real-time mood entries for a couple (both partners)
  Stream<List<MoodModel>> getMoodStream(String coupleId) {
    return _firestore
        .collection('moods')
        .where('coupleId', isEqualTo: coupleId)
        .orderBy('timestamp', descending: true)
        .limit(30)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MoodModel.fromFirestore(doc))
            .toList());
  }

  // Get today's mood for a user
  Stream<MoodModel?> getTodayMood(String userId) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return _firestore
        .collection('moods')
        .where('userId', isEqualTo: userId)
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('timestamp', isLessThan: Timestamp.fromDate(endOfDay))
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) => snapshot.docs.isNotEmpty
            ? MoodModel.fromFirestore(snapshot.docs.first)
            : null);
  }

  // Add or update today's mood
  Future<MoodModel> setTodayMood({
    required String userId,
    required String coupleId,
    required MoodType mood,
    String? note,
    Map<String, dynamic> activities = const {},
    bool isShared = true,
  }) async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      final query = await _firestore
          .collection('moods')
          .where('userId', isEqualTo: userId)
          .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('timestamp', isLessThan: Timestamp.fromDate(endOfDay))
          .limit(1)
          .get();

      MoodModel moodModel;
      if (query.docs.isNotEmpty) {
        // Update existing mood
        final doc = query.docs.first;
        moodModel = MoodModel.fromFirestore(doc).copyWith(
          mood: mood,
          note: note,
          activities: activities,
          isShared: isShared,
          updatedAt: now,
        );
        await doc.reference.update(moodModel.toFirestore());
      } else {
        // Create new mood
        final docRef = await _firestore.collection('moods').add({});
        moodModel = MoodModel(
          id: docRef.id,
          userId: userId,
          coupleId: coupleId,
          mood: mood,
          note: note,
          timestamp: now,
          activities: activities,
          isShared: isShared,
          createdAt: now,
          updatedAt: now,
        );
        await docRef.set(moodModel.toFirestore());
      }
      return moodModel;
    } catch (e) {
      throw Exception('Failed to set mood: $e');
    }
  }

  // Get partner's latest mood
  Stream<MoodModel?> getPartnerLatestMood(String partnerId) {
    return _firestore
        .collection('moods')
        .where('userId', isEqualTo: partnerId)
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) => snapshot.docs.isNotEmpty
            ? MoodModel.fromFirestore(snapshot.docs.first)
            : null);
  }

  // Get mood statistics for a user
  Future<Map<String, int>> getMoodStats(String userId, {int days = 30}) async {
    try {
      final since = DateTime.now().subtract(Duration(days: days));
      final moods = await _firestore
          .collection('moods')
          .where('userId', isEqualTo: userId)
          .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
          .get();
      final stats = <String, int>{};
      for (final doc in moods.docs) {
        final mood = MoodModel.fromFirestore(doc);
        final moodName = mood.mood.toString().split('.').last;
        stats[moodName] = (stats[moodName] ?? 0) + 1;
      }
      return stats;
    } catch (e) {
      throw Exception('Failed to get mood stats: $e');
    }
  }
} 