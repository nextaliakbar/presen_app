import 'package:drift/drift.dart';
import 'package:presen_app/core/database/app_database.dart';
import 'package:presen_app/core/database/tables/users.dart';
import 'package:presen_app/core/enums/gender.dart';
import 'package:presen_app/core/utils/bcrypt.dart';
import 'package:presen_app/features/auth/domain/entities/auth.dart';
import 'package:presen_app/features/profile/domain/entities/profile.dart';

part 'user_dao.g.dart';

@DriftAccessor(tables: [Users])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  final AppDatabase db;

  UserDao(this.db) : super(db);

  Future<User?> login(String email, String password) async {
    final user = await (select(
      users,
    )..where((u) => u.email.equals(email))).getSingleOrNull();

    if (user == null) return null;

    if (!Bcrypt.checkPassword(password, user.password)) return null;

    return user;
  }

  Future<bool> emailExists(String email) async {
    final user = await (select(
      users,
    )..where((u) => u.email.equals(email))).getSingleOrNull();

    return user != null;
  }

  Future<void> register(RegisterUser user) async {
    await into(users).insert(
      UsersCompanion.insert(
        name: user.name,
        position: 'Admin SPPG',
        email: user.email,
        password: Bcrypt.hashPassword(user.password),
        gender: user.gender.value,
      ),
    );
  }

  Future<Profile?> getProfile(int id) async {
    final user = await (select(
      users,
    )..where((u) => u.id.equals(id))).getSingleOrNull();

    if (user == null) return null;

    return Profile(
      imagePath: user.image,
      name: user.name,
      position: user.position,
      email: user.email,
      password: user.password,
      gender: Gender.values.byName(user.gender),
    );
  }

  Future<void> saveProfile(UpsertProfile profile) async {
    await (update(users)..where((u) => u.id.equals(profile.id))).write(
      UsersCompanion(
        id: Value(profile.id),
        image: Value(profile.imagePath),
        name: Value(profile.name),
        position: Value(profile.position),
        email: Value(profile.email),
        password: Value(profile.password),
        gender: Value(profile.gender.value),
      ),
    );
  }
}
