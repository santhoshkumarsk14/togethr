import '../entities/user.dart';

abstract class AuthRepository {
  Future<User> signUp({
    required String email,
    required String password,
    required String displayName,
    int? age,
    String? gender,
    String? location,
  });

  Future<User> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<User?> getCurrentUser();

  Stream<User?> userStream(String userId);

  Future<String> createCoupleCode(String userId);

  Future<User> joinWithCode(String code, String userId);

  Future<bool> hasCompletedOnboarding(String userId);

  Future<void> markOnboardingCompleted(String userId);

  Future<Map<String, dynamic>> getOnboardingProgress(String userId);
}