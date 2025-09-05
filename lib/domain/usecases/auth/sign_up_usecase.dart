import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';

class SignUpUseCase {
  final AuthRepository authRepository;

  SignUpUseCase(this.authRepository);

  Future<User> execute({
    required String email,
    required String password,
    required String displayName,
    int? age,
    String? gender,
    String? location,
  }) async {
    return await authRepository.signUp(
      email: email,
      password: password,
      displayName: displayName,
      age: age,
      gender: gender,
      location: location,
    );
  }
}