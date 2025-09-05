import 'package:hive/hive.dart';
import '../../domain/entities/user.dart';

abstract class UserLocalDataSource {
  Future<void> saveUser(User user);
  Future<User?> getUser();
  Future<void> clearUser();
}

class UserLocalDataSourceImpl implements UserLocalDataSource {
  static const String _userBoxName = 'userBox';
  static const String _userKey = 'currentUser';

  @override
  Future<void> saveUser(User user) async {
    final box = await Hive.openBox(_userBoxName);
    await box.put(_userKey, {
      'id': user.id,
      'email': user.email,
      'displayName': user.displayName,
      'photoURL': user.photoURL,
      'partnerId': user.partnerId,
      'coupleCode': user.coupleCode,
      'createdAt': user.createdAt.toIso8601String(),
      'lastSeen': user.lastSeen.toIso8601String(),
      'isOnline': user.isOnline,
      'preferences': user.preferences,
      'fcmTokens': user.fcmTokens,
      'age': user.age,
      'gender': user.gender,
      'location': user.location,
    });
  }

  @override
  Future<User?> getUser() async {
    final box = await Hive.openBox(_userBoxName);
    final userData = box.get(_userKey);
    if (userData == null) return null;

    return User(
      id: userData['id'],
      email: userData['email'],
      displayName: userData['displayName'],
      photoURL: userData['photoURL'],
      partnerId: userData['partnerId'],
      coupleCode: userData['coupleCode'],
      createdAt: DateTime.parse(userData['createdAt']),
      lastSeen: DateTime.parse(userData['lastSeen']),
      isOnline: userData['isOnline'] ?? false,
      preferences: Map<String, dynamic>.from(userData['preferences'] ?? {}),
      fcmTokens: List<String>.from(userData['fcmTokens'] ?? []),
      age: userData['age'],
      gender: userData['gender'],
      location: userData['location'],
    );
  }

  @override
  Future<void> clearUser() async {
    final box = await Hive.openBox(_userBoxName);
    await box.delete(_userKey);
  }
}