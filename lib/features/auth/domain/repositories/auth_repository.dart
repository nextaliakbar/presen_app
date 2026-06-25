import 'package:presen_app/core/database/app_database.dart';
import 'package:presen_app/features/auth/domain/entities/auth.dart';

abstract class IAuthRepository {
  Future<User?> login(String email, String password);

  Future<bool> emailExists(String email);

  Future<void> register(RegisterUser user);
}

class AuthRepositoryImpl implements IAuthRepository {
  final AppDatabase _appDatabase;

  const AuthRepositoryImpl(this._appDatabase);

  @override
  Future<User?> login(String email, String password) {
    return _appDatabase.userDao.login(email, password);
  }

  @override
  Future<bool> emailExists(String email) {
    return _appDatabase.userDao.emailExists(email);
  }

  @override
  Future<void> register(RegisterUser user) async {
    await _appDatabase.userDao.register(user);
  }
}
