import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user.dart';

abstract class AuthRemoteDataSource {
  Future<firebase_auth.UserCredential> signUp({
    required String email,
    required String password,
  });

  Future<firebase_auth.UserCredential> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();

  firebase_auth.User? getCurrentUser();

  Stream<firebase_auth.User?> userStream(String userId);

  Future<void> saveUserProfile(User user);

  Future<User> getUserProfile(String userId);

  Future<String> createCoupleCode(String userId);

  Future<User> joinWithCode(String code, String userId);

  Future<bool> hasCompletedOnboarding(String userId);

  Future<void> markOnboardingCompleted(String userId);

  Future<Map<String, dynamic>> getOnboardingProgress(String userId);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSourceImpl({
    required firebase_auth.FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  })  : _firebaseAuth = firebaseAuth,
        _firestore = firestore;

  @override
  Future<firebase_auth.UserCredential> signUp({
    required String email,
    required String password,
  }) async {
    return await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<firebase_auth.UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  @override
  firebase_auth.User? getCurrentUser() {
    return _firebaseAuth.currentUser;
  }

  @override
  Stream<firebase_auth.User?> userStream(String userId) {
    return _firebaseAuth.authStateChanges();
  }

  @override
  Future<void> saveUserProfile(User user) async {
    await _firestore.collection('users').doc(user.id).set({
      'email': user.email,
      'displayName': user.displayName,
      'photoURL': user.photoURL,
      'partnerId': user.partnerId,
      'coupleCode': user.coupleCode,
      'createdAt': Timestamp.fromDate(user.createdAt),
      'lastSeen': Timestamp.fromDate(user.lastSeen),
      'isOnline': user.isOnline,
      'preferences': user.preferences,
      'fcmTokens': user.fcmTokens,
      if (user.age != null) 'age': user.age,
      if (user.gender != null) 'gender': user.gender,
      if (user.location != null) 'location': user.location,
    });
  }

  @override
  Future<User> getUserProfile(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (!doc.exists) {
      throw Exception('User not found');
    }

    final data = doc.data()!;
    return User(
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

  @override
  Future<String> createCoupleCode(String userId) async {
    final code = _generateCoupleCode();
    await _firestore.collection('users').doc(userId).update({
      'coupleCode': code,
    });
    return code;
  }

  @override
  Future<User> joinWithCode(String code, String userId) async {
    final query = await _firestore
        .collection('users')
        .where('coupleCode', isEqualTo: code)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      throw Exception('Invalid couple code');
    }

    final partnerDoc = query.docs.first;
    final partnerId = partnerDoc.id;

    // Update both users
    await _firestore.collection('users').doc(userId).update({
      'partnerId': partnerId,
    });

    await _firestore.collection('users').doc(partnerId).update({
      'partnerId': userId,
    });

    return await getUserProfile(partnerId);
  }

  @override
  Future<bool> hasCompletedOnboarding(String userId) async {
    final doc = await _firestore.collection('onboarding').doc(userId).get();
    return doc.exists && doc.data()?['completed'] == true;
  }

  @override
  Future<void> markOnboardingCompleted(String userId) async {
    await _firestore.collection('onboarding').doc(userId).set({
      'completed': true,
      'completedAt': Timestamp.now(),
    });
  }

  @override
  Future<Map<String, dynamic>> getOnboardingProgress(String userId) async {
    final doc = await _firestore.collection('onboarding').doc(userId).get();
    return doc.exists ? doc.data() ?? {} : {};
  }

  String _generateCoupleCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    return List.generate(6, (index) => chars[random % chars.length]).join();
  }
}