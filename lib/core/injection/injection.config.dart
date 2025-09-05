// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:firebase_storage/firebase_storage.dart' as _i457;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:togethr/core/injection/injection.dart' as _i828;
import 'package:togethr/data/datasources/auth_remote_datasource.dart' as _i814;
import 'package:togethr/data/datasources/message_remote_datasource.dart'
    as _i163;
import 'package:togethr/data/datasources/user_local_datasource.dart' as _i557;
import 'package:togethr/domain/repositories/auth_repository.dart' as _i66;
import 'package:togethr/domain/repositories/message_repository.dart' as _i243;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final registerModule = _$RegisterModule();
    gh.singleton<_i59.FirebaseAuth>(() => registerModule.firebaseAuth);
    gh.singleton<_i974.FirebaseFirestore>(() => registerModule.firestore);
    gh.singleton<_i457.FirebaseStorage>(() => registerModule.storage);
    gh.singleton<_i557.UserLocalDataSource>(
        () => registerModule.userLocalDataSource());
    gh.singleton<_i814.AuthRemoteDataSource>(
        () => registerModule.authRemoteDataSource(
              gh<_i59.FirebaseAuth>(),
              gh<_i974.FirebaseFirestore>(),
            ));
    gh.singleton<_i163.MessageRemoteDataSource>(
        () => registerModule.messageRemoteDataSource(
              gh<_i59.FirebaseAuth>(),
              gh<_i974.FirebaseFirestore>(),
            ));
    gh.singleton<_i243.MessageRepository>(() =>
        registerModule.messageRepository(gh<_i163.MessageRemoteDataSource>()));
    gh.singleton<_i66.AuthRepository>(() => registerModule.authRepository(
          gh<_i814.AuthRemoteDataSource>(),
          gh<_i557.UserLocalDataSource>(),
        ));
    return this;
  }
}

class _$RegisterModule extends _i828.RegisterModule {}
