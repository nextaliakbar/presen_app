import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:presen_app/core/database/app_database.dart';
import 'package:presen_app/core/database/tables/presens.dart';
import 'package:presen_app/core/database/tables/users.dart';
import 'package:presen_app/core/system/app_system.dart';
import 'package:presen_app/features/attendance/domain/entities/attendance.dart';
import 'package:presen_app/features/history/domain/entities/history.dart';

part 'presen_dao.g.dart';

@DriftAccessor(tables: [Users, Presens])
class PresenDao extends DatabaseAccessor<AppDatabase> with _$PresenDaoMixin {
  final AppDatabase db;

  PresenDao(this.db) : super(db);

  Future<int> getAttendanceId(int userId) async {
    final now = DateTime.now();

    final startDate = DateTime(now.year, now.month, now.day);

    final endDate = startDate.add(const Duration(days: 1));

    final presen =
        await (select(presens)..where(
              (p) =>
                  p.userId.equals(userId) &
                  p.updatedAt.isBiggerOrEqualValue(startDate) &
                  p.updatedAt.isSmallerThanValue(endDate),
            ))
            .getSingleOrNull();

    return presen?.id ?? 0;
  }

  Stream<List<HistoryCalendar>> getAllHistoryCalendars(int userId) async* {
    final query = select(presens)..where((p) => p.userId.equals(userId));

    yield* query.watch().map((rows) {
      return rows.map((row) {
        final checkInTime = row.checkInTime;

        final checkOutTime = row.checkOutTime;

        HistoryType type;

        if (checkInTime != null && checkOutTime != null) {
          type = HistoryType.full;
        } else {
          type = HistoryType.partial;
        }

        final dateTime = row.updatedAt;

        return HistoryCalendar(type: type, dateTime: dateTime);
      }).toList();
    });
  }

  Stream<History?> getHistory(int userId, DateTime currentDateTime) async* {
    final startDate = DateTime(
      currentDateTime.year,
      currentDateTime.month,
      currentDateTime.day,
    );

    final endDate = startDate.add(const Duration(days: 1));

    final query = select(presens)
      ..where(
        (presen) =>
            presen.userId.equals(userId) &
            presen.updatedAt.isBiggerOrEqualValue(startDate) &
            presen.updatedAt.isSmallerThanValue(endDate),
      );

    yield* query.watchSingleOrNull().map((row) {
      if (row == null) return null;

      var isCheckInDone = false;

      var isCheckOutDone = false;

      final checkInTime = row.checkInTime;

      final checkOutTime = row.checkOutTime;

      final checkInLatitude = row.checkInLatitude;

      final checkInLongitude = row.checkInLongitude;

      final checkInLocation = row.checkInLocation;

      final checkOutLatitude = row.checkOutLatitude;

      final checkOutLongitude = row.checkOutLongitude;

      final checkOutLocation = row.checkOutLocation;

      if (checkInTime != null ||
          checkInLatitude != null ||
          checkInLongitude != null ||
          checkInLocation != null) {
        isCheckInDone = true;
      }

      if (checkOutTime != null ||
          checkOutLatitude != null ||
          checkOutLongitude != null ||
          checkOutLocation != null) {
        isCheckOutDone = true;
      }

      return History(
        isCheckInDone: isCheckInDone,
        isCheckOutDone: isCheckOutDone,
        checkInTime: checkInTime,
        checkOutTime: checkOutTime,
        checkInLatitude: checkInLatitude,
        checkInLongitude: checkInLongitude,
        checkInLocation: checkInLocation,
        checkOutLatitude: checkOutLatitude,
        checkOutLongitude: checkOutLongitude,
        checkOutLocation: checkOutLocation,
      );
    });
  }

  Stream<String?> getAttendance(int id, AttendanceType type) async* {
    final now = DateTime.now();

    final query = select(presens)
      ..where(
        (presen) =>
            presen.id.equals(id) & presen.updatedAt.isSmallerOrEqualValue(now),
      );

    yield* query.watchSingleOrNull().map((row) {
      if (row == null) return null;

      final timeFormat = DateFormat('HH:mm');

      if (type == AttendanceType.check_in) {
        final checkInTime = row.checkInTime;

        if (checkInTime == null) return null;

        return '${timeFormat.format(checkInTime)}';
      } else {
        final checkOutTime = row.checkOutTime;

        if (checkOutTime == null) return null;

        return '${timeFormat.format(checkOutTime)}';
      }
    });
  }

  Future<bool> attendanceExists(AttendanceType type) async {
    final id = await AppSystem.getCurrentPresenId();

    final presen = await (select(
      presens,
    )..where((presen) => presen.id.equals(id))).getSingleOrNull();

    if (presen == null) return false;

    if (type == AttendanceType.check_in) {
      return presen.checkInTime != null;
    } else {
      return presen.checkOutTime != null;
    }
  }

  Future<int> attendance({
    required int id,
    required int userId,
    required AttendanceType type,
    required Attendance attendance,
  }) async {
    final presen = PresensCompanion(
      id: id == 0 ? const Value.absent() : Value(id),
      userId: Value(userId),
      checkInTime: type == AttendanceType.check_out
          ? const Value.absent()
          : Value(attendance.time),
      checkOutTime: type == AttendanceType.check_in
          ? const Value.absent()
          : Value(attendance.time),
      checkInLatitude: type == AttendanceType.check_out
          ? const Value.absent()
          : Value(attendance.latitude),
      checkInLongitude: type == AttendanceType.check_out
          ? const Value.absent()
          : Value(attendance.longitude),
      checkInLocation: type == AttendanceType.check_out
          ? const Value.absent()
          : Value(attendance.loction),
      checkOutLatitude: type == AttendanceType.check_in
          ? const Value.absent()
          : Value(attendance.latitude),
      checkOutLongitude: type == AttendanceType.check_in
          ? const Value.absent()
          : Value(attendance.longitude),
      checkOutLocation: type == AttendanceType.check_in
          ? const Value.absent()
          : Value(attendance.loction),
    );

    final row = await into(
      presens,
    ).insertReturning(presen, onConflict: DoUpdate((_) => presen));

    return row.id;
  }
}
