import 'package:drift/drift.dart';
import 'package:presen_app/core/database/app_database.dart';
import 'package:presen_app/core/database/tables/settings.dart';

part 'setting_dao.g.dart';

@DriftAccessor(tables: [Settings])
class SettingDao extends DatabaseAccessor<AppDatabase> with _$SettingDaoMixin {
  final AppDatabase db;

  SettingDao(this.db) : super(db);
}