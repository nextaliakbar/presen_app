import 'package:drift/drift.dart';
import 'package:presen_app/core/database/app_database.dart';
import 'package:presen_app/core/database/tables/newses.dart';

part 'news_dao.g.dart';

@DriftAccessor(tables: [Newses])
class NewsDao extends DatabaseAccessor<AppDatabase> with _$NewsDaoMixin {
  final AppDatabase db;

  NewsDao(this.db) : super(db);
}