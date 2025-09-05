import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';

class SignInUseCase {
  final AuthRepository authRepository;

  SignInUseCase(this.authRepository);

  Future<User> execute({
    required String email,
    required String password,
  }) async {
    return await authRepository.signIn(
      email: email,
      password: password,
    );
  }
}