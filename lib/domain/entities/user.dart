class User {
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
  final int? age;
  final String? gender;
  final String? location;

  const User({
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

  User copyWith({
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
    return User(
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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}