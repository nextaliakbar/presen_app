import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presen_app/core/providers/app_provider.dart';
import 'package:presen_app/features/history/domain/entities/history.dart';
import 'package:presen_app/features/history/domain/repositories/history_repository.dart';

final historyRepositoryProvider = Provider<IHistoryRepository>((ref) {
  final appDatabase = ref.watch(appDatabaseProvider);

  return HistoryRepositoryImpl(appDatabase);
});

final historyCalendarStreamProvider =
    StreamProvider.autoDispose<List<HistoryCalendar>>((ref) {
      final currentIsLoggedIn = ref.watch(currentIsLoggedInProvider);

      if (!currentIsLoggedIn) return Stream<List<HistoryCalendar>>.value([]);

      final historyRepository = ref.watch(historyRepositoryProvider);

      final currentId = ref.watch(currentIdProvider);

      return historyRepository.watchHistoryCalendars(currentId);
    });

final currentDateTimeProvider = StateProvider<DateTime>(
  (ref) => DateTime.now(),
);

final historyStreamProvider = StreamProvider.autoDispose<History?>((ref) {
  final currentDateTime = ref.watch(currentDateTimeProvider);

  final currentIsLoggedIn = ref.watch(currentIsLoggedInProvider);

  if (!currentIsLoggedIn) return Stream<History?>.value(null);

  final historyRepository = ref.watch(historyRepositoryProvider);

  final currentId = ref.watch(currentIdProvider);

  return historyRepository.watchHistory(currentId, currentDateTime);
});
