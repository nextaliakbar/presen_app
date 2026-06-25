// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'presen_dao.dart';

// ignore_for_file: type=lint
mixin _$PresenDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $PresensTable get presens => attachedDatabase.presens;
  PresenDaoManager get managers => PresenDaoManager(this);
}

class PresenDaoManager {
  final _$PresenDaoMixin _db;
  PresenDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$PresensTableTableManager get presens =>
      $$PresensTableTableManager(_db.attachedDatabase, _db.presens);
}
