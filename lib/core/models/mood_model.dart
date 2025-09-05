import 'package:cloud_firestore/cloud_firestore.dart';

enum MoodType {
  veryHappy,
  happy,
  neutral,
  sad,
  verySad,
  excited,
  anxious,
  tired,
  energetic,
  romantic,
  stressed,
  grateful,
}

class MoodModel {
  final String id;
  final String userId;
  final String coupleId;
  final MoodType mood;
  final String? note;
  final DateTime timestamp;
  final Map<String, dynamic> activities; // Activities that influenced mood
  final bool isShared; // Whether partner can see this mood
  final DateTime createdAt;
  final DateTime updatedAt;

  MoodModel({
    required this.id,
    required this.userId,
    required this.coupleId,
    required this.mood,
    this.note,
    required this.timestamp,
    this.activities = const {},
    this.isShared = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MoodModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MoodModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      coupleId: data['coupleId'] ?? '',
      mood: MoodType.values.firstWhere(
        (e) => e.toString() == 'MoodType.${data['mood']}',
        orElse: () => MoodType.neutral,
      ),
      note: data['note'],
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      activities: data['activities'] ?? {},
      isShared: data['isShared'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'coupleId': coupleId,
      'mood': mood.toString().split('.').last,
      'note': note,
      'timestamp': Timestamp.fromDate(timestamp),
      'activities': activities,
      'isShared': isShared,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  MoodModel copyWith({
    String? id,
    String? userId,
    String? coupleId,
    MoodType? mood,
    String? note,
    DateTime? timestamp,
    Map<String, dynamic>? activities,
    bool? isShared,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MoodModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      coupleId: coupleId ?? this.coupleId,
      mood: mood ?? this.mood,
      note: note ?? this.note,
      timestamp: timestamp ?? this.timestamp,
      activities: activities ?? this.activities,
      isShared: isShared ?? this.isShared,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get moodEmoji {
    switch (mood) {
      case MoodType.veryHappy:
        return '😄';
      case MoodType.happy:
        return '🙂';
      case MoodType.neutral:
        return '😐';
      case MoodType.sad:
        return '😔';
      case MoodType.verySad:
        return '😢';
      case MoodType.excited:
        return '🤩';
      case MoodType.anxious:
        return '😰';
      case MoodType.tired:
        return '😴';
      case MoodType.energetic:
        return '💪';
      case MoodType.romantic:
        return '💕';
      case MoodType.stressed:
        return '😤';
      case MoodType.grateful:
        return '🙏';
    }
  }

  String get moodText {
    switch (mood) {
      case MoodType.veryHappy:
        return 'Very Happy';
      case MoodType.happy:
        return 'Happy';
      case MoodType.neutral:
        return 'Neutral';
      case MoodType.sad:
        return 'Sad';
      case MoodType.verySad:
        return 'Very Sad';
      case MoodType.excited:
        return 'Excited';
      case MoodType.anxious:
        return 'Anxious';
      case MoodType.tired:
        return 'Tired';
      case MoodType.energetic:
        return 'Energetic';
      case MoodType.romantic:
        return 'Romantic';
      case MoodType.stressed:
        return 'Stressed';
      case MoodType.grateful:
        return 'Grateful';
    }
  }

  bool get isToday => DateTime.now().difference(timestamp).inDays == 0;
} 