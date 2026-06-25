import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:presen_app/core/database/daos/user_dao.dart';
import 'package:presen_app/core/database/daos/presen_dao.dart';
import 'package:presen_app/core/database/daos/news_dao.dart';
import 'package:presen_app/core/database/daos/setting_dao.dart';
import 'package:presen_app/core/database/tables/users.dart';
import 'package:presen_app/core/database/tables/presens.dart';
import 'package:presen_app/core/database/tables/newses.dart';
import 'package:presen_app/core/database/tables/settings.dart';
import 'package:presen_app/core/utils/bcrypt.dart';
import 'package:presen_app/core/utils/date_time_formatter.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Users, Presens, Newses, Settings],
  daos: [UserDao, PresenDao, NewsDao, SettingDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  // TODO: implement schemaVersion
  int get schemaVersion => 1;

  UserDao get userDao => UserDao(this);
  PresenDao get presenDao => PresenDao(this);
  NewsDao get newsDao => NewsDao(this);
  SettingDao get settingDao => SettingDao(this);

  @override
  // TODO: implement migration
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();

      await customInsert(
        """
        INSERT INTO users (name, position, email, password, gender)
        VALUES (?,?,?,?,?)
        """,
        variables: [
          Variable('Akbar Rafsanjani'),
          Variable('Vice Precident'),
          Variable('akbar@example.com'),
          Variable(Bcrypt.hashPassword('Password123#')),
          Variable('male'),
        ],
      );

      // 1
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(DateTime(2026, 6, 1, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 1, 16).toUnix()),
          Variable(-8.2044919),
          Variable(113.5335305),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(DateTime(2026, 6, 1, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 1, 16).toUnix()),
        ],
      );

      // 2
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(null),
          Variable(DateTime(2026, 6, 2, 16).toUnix()),
          Variable(null),
          Variable(null),
          Variable(null),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(DateTime(2026, 6, 2, 16).toUnix()),
          Variable(DateTime(2026, 6, 2, 16).toUnix()),
        ],
      );

      // 3
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(DateTime(2026, 6, 3, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 3, 16).toUnix()),
          Variable(-8.2044919),
          Variable(113.5335305),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(DateTime(2026, 6, 3, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 3, 16).toUnix()),
        ],
      );

      // 4
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(DateTime(2026, 6, 4, 7, 30).toUnix()),
          Variable(null),
          Variable(-8.2044919),
          Variable(113.5335305),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(null),
          Variable(null),
          Variable(null),
          Variable(DateTime(2026, 6, 4, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 4, 7, 30).toUnix()),
        ],
      );

      // 5
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(DateTime(2026, 6, 5, 16).toUnix()),
          Variable(DateTime(2026, 6, 5, 16).toUnix()),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(DateTime(2026, 6, 5, 16).toUnix()),
          Variable(DateTime(2026, 6, 5, 16).toUnix()),
        ],
      );

      // 8
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(DateTime(2026, 6, 8, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 8, 16).toUnix()),
          Variable(-8.2044919),
          Variable(113.5335305),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(DateTime(2026, 6, 8, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 8, 16).toUnix()),
        ],
      );

      // 9
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(null),
          Variable(DateTime(2026, 6, 9, 16).toUnix()),
          Variable(null),
          Variable(null),
          Variable(null),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(DateTime(2026, 6, 9, 16).toUnix()),
          Variable(DateTime(2026, 6, 9, 16).toUnix()),
        ],
      );

      // 10
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(DateTime(2026, 6, 10, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 10, 16).toUnix()),
          Variable(-8.2044919),
          Variable(113.5335305),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(DateTime(2026, 6, 10, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 10, 16).toUnix()),
        ],
      );

      // 11
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(DateTime(2026, 6, 11, 7, 30).toUnix()),
          Variable(null),
          Variable(-8.2044919),
          Variable(113.5335305),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(null),
          Variable(null),
          Variable(null),
          Variable(DateTime(2026, 6, 11, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 11, 7, 30).toUnix()),
        ],
      );

      // 12
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(DateTime(2026, 6, 12, 16).toUnix()),
          Variable(DateTime(2026, 6, 12, 16).toUnix()),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(DateTime(2026, 6, 12, 16).toUnix()),
          Variable(DateTime(2026, 6, 12, 16).toUnix()),
        ],
      );

      // 15
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(DateTime(2026, 6, 15, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 15, 16).toUnix()),
          Variable(-8.2044919),
          Variable(113.5335305),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(DateTime(2026, 6, 15, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 15, 16).toUnix()),
        ],
      );

      // 16
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(null),
          Variable(DateTime(2026, 6, 16, 16).toUnix()),
          Variable(null),
          Variable(null),
          Variable(null),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(DateTime(2026, 6, 16, 16).toUnix()),
          Variable(DateTime(2026, 6, 16, 16).toUnix()),
        ],
      );

      // 17
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(DateTime(2026, 6, 17, 17, 30).toUnix()),
          Variable(DateTime(2026, 6, 17, 16).toUnix()),
          Variable(-8.2044919),
          Variable(113.5335305),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(DateTime(2026, 6, 17, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 17, 16).toUnix()),
        ],
      );

      // 18
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(DateTime(2026, 6, 18, 7, 30).toUnix()),
          Variable(null),
          Variable(-8.2044919),
          Variable(113.5335305),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(null),
          Variable(null),
          Variable(null),
          Variable(DateTime(2026, 6, 18, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 18, 7, 30).toUnix()),
        ],
      );

      // 19
      await customInsert(
        """
        INSERT INTO presens (user_id, check_in_time, check_out_time, check_in_latitude, 
        check_in_longitude, check_in_location, check_out_latitude, check_out_longitude, 
        check_out_location, created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)
        """,
        variables: [
          Variable(1),
          Variable(DateTime(2026, 6, 19, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 19, 7, 30).toUnix()),
          Variable(-8.2044919),
          Variable(113.5335305),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(-8.2044936),
          Variable(113.5335304),
          Variable(
            'QGWM+6CM, Bangsalsari, Kecamatan Bangsalsari, Kabupaten Jember, 68154',
          ),
          Variable(DateTime(2026, 6, 19, 7, 30).toUnix()),
          Variable(DateTime(2026, 6, 19, 7, 30).toUnix()),
        ],
      );
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();

    final file = File(path.join(dbFolder.path, 'presen_app.sqlite'));

    return NativeDatabase.createInBackground(
      file,
      setup: (database) {
        database.execute('PRAGMA foreign_keys = ON');
      },
      logStatements: kDebugMode,
    );
  });
}
