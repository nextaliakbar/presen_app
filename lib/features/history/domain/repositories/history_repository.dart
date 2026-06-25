import 'package:presen_app/core/database/app_database.dart';
import 'package:presen_app/features/history/domain/entities/history.dart';

abstract class IHistoryRepository {
  Future<int> fetchAttendanceId(int userId);

  Stream<List<HistoryCalendar>> watchHistoryCalendars(int userId);

  Stream<History?> watchHistory(int userId, DateTime currentDateTime);
}

class HistoryRepositoryImpl implements IHistoryRepository {
  final AppDatabase _appDatabase;

  const HistoryRepositoryImpl(this._appDatabase);

  @override
  Stream<List<HistoryCalendar>> watchHistoryCalendars(int userId) {
    return _appDatabase.presenDao.getAllHistoryCalendars(userId);
  }

  @override
  Stream<History?> watchHistory(int userId, DateTime currentDateTime) {
    return _appDatabase.presenDao.getHistory(userId, currentDateTime);
  }

  @override
  Future<int> fetchAttendanceId(int userId) {
    return _appDatabase.presenDao.getAttendanceId(userId);
  }
}
