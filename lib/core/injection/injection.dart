import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/message_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/message_repository_impl.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/datasources/message_remote_datasource.dart';
import '../../data/datasources/user_local_datasource.dart';
import 'injection.g.dart';

final getIt = GetIt.instance;

@InjectableInit()
void configureDependencies() => $initGetIt(getIt);

@module
abstract class RegisterModule {
  @singleton
  FirebaseAuth get firebaseAuth => FirebaseAuth.instance;

  @singleton
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  @singleton
  FirebaseStorage get storage => FirebaseStorage.instance;

  @singleton
  AuthRemoteDataSource authRemoteDataSource(
    FirebaseAuth firebaseAuth,
    FirebaseFirestore firestore,
  ) =>
      AuthRemoteDataSourceImpl(
        firebaseAuth: firebaseAuth,
        firestore: firestore,
      );

  @singleton
  UserLocalDataSource userLocalDataSource() => UserLocalDataSourceImpl();

  @singleton
  AuthRepository authRepository(
    AuthRemoteDataSource authRemoteDataSource,
    UserLocalDataSource userLocalDataSource,
  ) =>
      AuthRepositoryImpl(
        authRemoteDataSource: authRemoteDataSource,
        userLocalDataSource: userLocalDataSource,
      );

  @singleton
  MessageRemoteDataSource messageRemoteDataSource(
    FirebaseAuth firebaseAuth,
    FirebaseFirestore firestore,
  ) =>
      MessageRemoteDataSourceImpl(
        firebaseAuth: firebaseAuth,
        firestore: firestore,
      );

  @singleton
  MessageRepository messageRepository(
    MessageRemoteDataSource messageRemoteDataSource,
  ) =>
      MessageRepositoryImpl(
        messageRemoteDataSource: messageRemoteDataSource,
      );
}