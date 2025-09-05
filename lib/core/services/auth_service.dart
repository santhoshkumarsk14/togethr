import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import '../models/user_model.dart';
import '../firebase_config.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseConfig.auth;
  final FirebaseFirestore _firestore = FirebaseConfig.firestore;

  // Current user
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  // User model stream
  Stream<UserModel?> userStream(String userId) {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        _currentUser = null;
        return null;
      }
      return await _getUserModel(firebaseUser.uid);
    });
  }

  // Get user model from Firestore
  Future<UserModel?> _getUserModel(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        _currentUser = UserModel.fromFirestore(doc);
        return _currentUser;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Sign up with email and password
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String displayName,
    int? age,
    String? gender,
    String? location,
  }) async {
    try {
      // Create Firebase Auth user
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = userCredential.user!;
      await firebaseUser.updateDisplayName(displayName);

      // Create user document in Firestore
      final userModel = UserModel(
        id: firebaseUser.uid,
        email: email,
        displayName: displayName,
        photoURL: null,
        createdAt: DateTime.now(),
        lastSeen: DateTime.now(),
        fcmTokens: [],
        age: age,
        gender: gender,
        location: location,
        preferences: {
          if (age != null) 'age': age,
          if (gender != null) 'gender': gender,
          if (location != null) 'location': location,
        },
      );

      await _firestore.collection('users').doc(firebaseUser.uid).set(userModel.toFirestore());
      _currentUser = userModel;

      return userModel;
    } catch (e) {
      throw Exception('Signup failed: ${e.toString()}');
    }
  }

  // Sign in with email and password
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = userCredential.user!;
      final userModel = await _getUserModel(firebaseUser.uid);

      if (userModel == null) {
        throw Exception('User data not found');
      }

      // Update last seen
      await _firestore.collection('users').doc(firebaseUser.uid).update({
        'lastSeen': Timestamp.now(),
      });

      _currentUser = userModel;
      return userModel;
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _currentUser = null;
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  // Initialize from stored auth state
  Future<void> initialize() async {
    // Firebase Auth handles persistence automatically
    final firebaseUser = _auth.currentUser;
    if (firebaseUser != null) {
      _currentUser = await _getUserModel(firebaseUser.uid);
    }
  }

  // Get current Firebase user
  User? get currentFirebaseUser => _auth.currentUser;

  // Partner relationship management
  Future<void> setPartnerId(String userId, String partnerId) async {
    await _firestore.collection('users').doc(userId).update({
      'partnerId': partnerId,
    });
  }

  Future<String?> getPartnerId(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return doc.data()?['partnerId'] as String?;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> removePartnerId(String userId) async {
    await _firestore.collection('users').doc(userId).update({
      'partnerId': null,
    });
  }

  // Couple ID management
  Future<void> setCoupleId(String userId, String coupleId) async {
    await _firestore.collection('users').doc(userId).update({
      'coupleId': coupleId,
    });
  }

  Future<String?> getCoupleId(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return doc.data()?['coupleId'] as String?;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> removeCoupleId(String userId) async {
    await _firestore.collection('users').doc(userId).update({
      'coupleId': null,
    });
  }

  // Create couple code
  Future<String> createCoupleCode(String userId) async {
    try {
      // Generate a random 6-digit code
      final code = (100000 + Random().nextInt(900000)).toString();

      // Store the code with user ID
      await _firestore.collection('couple_codes').doc(code).set({
        'userId': userId,
        'createdAt': Timestamp.now(),
        'expiresAt': Timestamp.fromDate(DateTime.now().add(const Duration(hours: 24))),
      });

      return code;
    } catch (e) {
      throw Exception('Failed to create couple code: $e');
    }
  }

  // Join with code
  Future<UserModel> joinWithCode(String code, String userId) async {
    try {
      final codeDoc = await _firestore.collection('couple_codes').doc(code).get();

      if (!codeDoc.exists) {
        throw Exception('Invalid code');
      }

      final codeData = codeDoc.data()!;
      final partnerId = codeData['userId'] as String;
      final expiresAt = (codeData['expiresAt'] as Timestamp).toDate();

      if (DateTime.now().isAfter(expiresAt)) {
        throw Exception('Code has expired');
      }

      // Get partner user data
      final partnerDoc = await _firestore.collection('users').doc(partnerId).get();
      if (!partnerDoc.exists) {
        throw Exception('Partner not found');
      }

      final partnerUser = UserModel.fromFirestore(partnerDoc);

      // Generate couple ID
      final coupleId = _generateCoupleId(userId, partnerId);

      // Update both users
      await setPartnerId(userId, partnerId);
      await setPartnerId(partnerId, userId);
      await setCoupleId(userId, coupleId);
      await setCoupleId(partnerId, coupleId);

      // Delete the used code
      await codeDoc.reference.delete();

      return partnerUser;
    } catch (e) {
      throw Exception('Failed to join with code: $e');
    }
  }

  String _generateCoupleId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  // Onboarding state management
  Future<bool> hasCompletedOnboarding(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return doc.data()?['onboardingCompleted'] == true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> markOnboardingCompleted(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'onboardingCompleted': true,
      });
    } catch (e) {
      throw Exception('Failed to mark onboarding as completed: $e');
    }
  }

  // Get onboarding progress
  Future<Map<String, dynamic>> getOnboardingProgress(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        final data = doc.data()!;
        return {
          'onboardingCompleted': data['onboardingCompleted'] ?? false,
          'currentStep': data['currentStep'] ?? 0,
          'completedSteps': data['completedSteps'] ?? [],
        };
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  // Update user profile
  Future<void> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('users').doc(userId).update(updates);
      // Refresh current user
      _currentUser = await _getUserModel(userId);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }
}