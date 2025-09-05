import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:togethr/domain/entities/user.dart';
import 'package:togethr/domain/repositories/auth_repository.dart';
import 'package:togethr/domain/usecases/auth/sign_in_usecase.dart';

@GenerateMocks([AuthRepository])
import 'sign_in_usecase_test.mocks.dart';

void main() {
  late SignInUseCase signInUseCase;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    signInUseCase = SignInUseCase(mockAuthRepository);
  });

  test('should return user when sign in is successful', () async {
    // Arrange
    const email = 'test@example.com';
    const password = 'password123';
    final expectedUser = User(
      id: '1',
      email: email,
      displayName: 'Test User',
      createdAt: DateTime.now(),
      lastSeen: DateTime.now(),
    );

    when(mockAuthRepository.signIn(
      email: email,
      password: password,
    )).thenAnswer((_) async => expectedUser);

    // Act
    final result = await signInUseCase.execute(
      email: email,
      password: password,
    );

    // Assert
    expect(result, expectedUser);
    verify(mockAuthRepository.signIn(
      email: email,
      password: password,
    )).called(1);
    verifyNoMoreInteractions(mockAuthRepository);
  });
}