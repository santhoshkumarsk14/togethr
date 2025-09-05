import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../datasources/user_local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource authRemoteDataSource;
  final UserLocalDataSource userLocalDataSource;

  AuthRepositoryImpl({
    required this.authRemoteDataSource,
    required this.userLocalDataSource,
  });

  @override
  Future<User> signUp({
    required String email,
    required String password,
    required String displayName,
    int? age,
    String? gender,
    String? location,
  }) async {
    final firebaseUser = await authRemoteDataSource.signUp(
      email: email,
      password: password,
    );

    final user = User(
      id: firebaseUser.user!.uid,
      email: email,
      displayName: displayName,
      createdAt: DateTime.now(),
      lastSeen: DateTime.now(),
      age: age,
      gender: gender,
      location: location,
    );

    // Save user profile to Firestore
    await authRemoteDataSource.saveUserProfile(user);

    // Cache locally
    await userLocalDataSource.saveUser(user);

    return user;
  }

  @override
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    final firebaseUser = await authRemoteDataSource.signIn(
      email: email,
      password: password,
    );

    // Get user profile from Firestore
    final user = await authRemoteDataSource.getUserProfile(firebaseUser.user!.uid);

    // Cache locally
    await userLocalDataSource.saveUser(user);

    return user;
  }

  @override
  Future<void> signOut() async {
    await authRemoteDataSource.signOut();
    await userLocalDataSource.clearUser();
  }

  @override
  Future<User?> getCurrentUser() async {
    final firebaseUser = authRemoteDataSource.getCurrentUser();
    if (firebaseUser == null) return null;

    // Try local cache first
    User? user = await userLocalDataSource.getUser();
    if (user != null) return user;

    // Fallback to remote
    user = await authRemoteDataSource.getUserProfile(firebaseUser.uid);
    await userLocalDataSource.saveUser(user);
    return user;
  }

  @override
  Stream<User?> userStream(String userId) {
    return authRemoteDataSource.userStream(userId).asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      return await authRemoteDataSource.getUserProfile(userId);
    });
  }

  @override
  Future<String> createCoupleCode(String userId) async {
    return await authRemoteDataSource.createCoupleCode(userId);
  }

  @override
  Future<User> joinWithCode(String code, String userId) async {
    final partnerUser = await authRemoteDataSource.joinWithCode(code, userId);
    await userLocalDataSource.saveUser(partnerUser);
    return partnerUser;
  }

  @override
  Future<bool> hasCompletedOnboarding(String userId) async {
    return await authRemoteDataSource.hasCompletedOnboarding(userId);
  }

  @override
  Future<void> markOnboardingCompleted(String userId) async {
    await authRemoteDataSource.markOnboardingCompleted(userId);
  }

  @override
  Future<Map<String, dynamic>> getOnboardingProgress(String userId) async {
    return await authRemoteDataSource.getOnboardingProgress(userId);
  }
}