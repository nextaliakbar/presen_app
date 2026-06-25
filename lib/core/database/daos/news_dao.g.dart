// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'news_dao.dart';

// ignore_for_file: type=lint
mixin _$NewsDaoMixin on DatabaseAccessor<AppDatabase> {
  $NewsesTable get newses => attachedDatabase.newses;
  NewsDaoManager get managers => NewsDaoManager(this);
}

class NewsDaoManager {
  final _$NewsDaoMixin _db;
  NewsDaoManager(this._db);
  $$NewsesTableTableManager get newses =>
      $$NewsesTableTableManager(_db.attachedDatabase, _db.newses);
}
