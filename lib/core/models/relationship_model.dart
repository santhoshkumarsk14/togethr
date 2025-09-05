import 'package:cloud_firestore/cloud_firestore.dart';

class RelationshipModel {
  final String id;
  final String coupleId;
  final DateTime? anniversaryDate;
  final String? relationshipStatus;
  final String? relationshipType;
  final String? coverPhotoUrl;
  final String? bio;
  final Map<String, dynamic> preferences;
  final DateTime createdAt;
  final DateTime updatedAt;

  RelationshipModel({
    required this.id,
    required this.coupleId,
    this.anniversaryDate,
    this.relationshipStatus,
    this.relationshipType,
    this.coverPhotoUrl,
    this.bio,
    this.preferences = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  factory RelationshipModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RelationshipModel(
      id: doc.id,
      coupleId: data['coupleId'] ?? '',
      anniversaryDate: data['anniversaryDate'] != null
          ? (data['anniversaryDate'] as Timestamp).toDate()
          : null,
      relationshipStatus: data['relationshipStatus'],
      relationshipType: data['relationshipType'],
      coverPhotoUrl: data['coverPhotoUrl'],
      bio: data['bio'],
      preferences: data['preferences'] ?? {},
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'coupleId': coupleId,
      'anniversaryDate': anniversaryDate != null
          ? Timestamp.fromDate(anniversaryDate!)
          : null,
      'relationshipStatus': relationshipStatus,
      'relationshipType': relationshipType,
      'coverPhotoUrl': coverPhotoUrl,
      'bio': bio,
      'preferences': preferences,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  RelationshipModel copyWith({
    String? id,
    String? coupleId,
    DateTime? anniversaryDate,
    String? relationshipStatus,
    String? relationshipType,
    String? coverPhotoUrl,
    String? bio,
    Map<String, dynamic>? preferences,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RelationshipModel(
      id: id ?? this.id,
      coupleId: coupleId ?? this.coupleId,
      anniversaryDate: anniversaryDate ?? this.anniversaryDate,
      relationshipStatus: relationshipStatus ?? this.relationshipStatus,
      relationshipType: relationshipType ?? this.relationshipType,
      coverPhotoUrl: coverPhotoUrl ?? this.coverPhotoUrl,
      bio: bio ?? this.bio,
      preferences: preferences ?? this.preferences,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods
  String get formattedAnniversaryDate {
    if (anniversaryDate == null) return '';
    return '${anniversaryDate!.month}/${anniversaryDate!.day}/${anniversaryDate!.year}';
  }

  bool get hasCoverPhoto => coverPhotoUrl != null && coverPhotoUrl!.isNotEmpty;

  bool get isComplete => anniversaryDate != null && relationshipStatus != null;
}