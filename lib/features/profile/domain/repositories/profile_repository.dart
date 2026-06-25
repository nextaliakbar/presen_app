import 'package:presen_app/core/database/app_database.dart';
import 'package:presen_app/features/profile/domain/entities/profile.dart';

abstract class IProfileRepository {
  Future<Profile?> fetchProfile(int id);

  Future<void> saveProfile(UpsertProfile profile);
}

class ProfileRepositoryImpl implements IProfileRepository {
  final AppDatabase _appDatabase;

  const ProfileRepositoryImpl(this._appDatabase);

  @override
  Future<Profile?> fetchProfile(int id) {
    return _appDatabase.userDao.getProfile(id);
  }

  @override
  Future<void> saveProfile(UpsertProfile profile) async {
    await _appDatabase.userDao.saveProfile(profile);
  }
}
