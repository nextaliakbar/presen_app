import 'package:presen_app/core/database/app_database.dart';
import 'package:presen_app/features/attendance/domain/entities/attendance.dart';

abstract class IAttendanceRepository {
  Stream<String?> watchAttendance(int id, AttendanceType type);

  Future<bool> attendanceExists(AttendanceType type);

  Future<int> attendance({
    required int id,
    required int userId,
    required AttendanceType type,
    required Attendance attendance,
  });
}

class AttendanceRepositoryImpl implements IAttendanceRepository {
  final AppDatabase _appDatabase;

  const AttendanceRepositoryImpl(this._appDatabase);

  @override
  Stream<String?> watchAttendance(int id, AttendanceType type) {
    return _appDatabase.presenDao.getAttendance(id, type);
  }

  @override
  Future<bool> attendanceExists(AttendanceType type) {
    return _appDatabase.presenDao.attendanceExists(type);
  }

  @override
  Future<int> attendance({
    required int id,
    required int userId,
    required AttendanceType type,
    required Attendance attendance,
  }) {
    return _appDatabase.presenDao.attendance(
      id: id,
      userId: userId,
      type: type,
      attendance: attendance,
    );
  }
}
