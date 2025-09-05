import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? photoURL;
  final String? partnerId;
  final String? coupleCode;
  final DateTime createdAt;
  final DateTime lastSeen;
  final bool isOnline;
  final Map<String, dynamic> preferences;
  final List<String> fcmTokens;

  // Additional profile fields
  final int? age;
  final String? gender;
  final String? location;

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoURL,
    this.partnerId,
    this.coupleCode,
    required this.createdAt,
    required this.lastSeen,
    this.isOnline = false,
    this.preferences = const {},
    this.fcmTokens = const [],
    this.age,
    this.gender,
    this.location,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      photoURL: data['photoURL'],
      partnerId: data['partnerId'],
      coupleCode: data['coupleCode'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastSeen: (data['lastSeen'] as Timestamp).toDate(),
      isOnline: data['isOnline'] ?? false,
      preferences: data['preferences'] ?? {},
      fcmTokens: List<String>.from(data['fcmTokens'] ?? []),
      age: data['age'],
      gender: data['gender'],
      location: data['location'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'partnerId': partnerId,
      'coupleCode': coupleCode,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastSeen': Timestamp.fromDate(lastSeen),
      'isOnline': isOnline,
      'preferences': preferences,
      'fcmTokens': fcmTokens,
      if (age != null) 'age': age,
      if (gender != null) 'gender': gender,
      if (location != null) 'location': location,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoURL,
    String? partnerId,
    String? coupleCode,
    DateTime? createdAt,
    DateTime? lastSeen,
    bool? isOnline,
    Map<String, dynamic>? preferences,
    List<String>? fcmTokens,
    int? age,
    String? gender,
    String? location,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      partnerId: partnerId ?? this.partnerId,
      coupleCode: coupleCode ?? this.coupleCode,
      createdAt: createdAt ?? this.createdAt,
      lastSeen: lastSeen ?? this.lastSeen,
      isOnline: isOnline ?? this.isOnline,
      preferences: preferences ?? this.preferences,
      fcmTokens: fcmTokens ?? this.fcmTokens,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      location: location ?? this.location,
    );
  }

  bool get isPaired => partnerId != null && partnerId!.isNotEmpty;

  // Alias for id to match Firebase User
  String get uid => id;
}