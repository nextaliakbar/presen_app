import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:presen_app/core/providers/app_provider.dart';
import 'package:presen_app/features/attendance/domain/entities/attendance.dart';
import 'package:presen_app/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:presen_app/features/attendance/presentation/controllers/attendance_controller.dart';

final attendanceRepositoryProvider = Provider<IAttendanceRepository>((ref) {
  final appDatabase = ref.watch(appDatabaseProvider);

  return AttendanceRepositoryImpl(appDatabase);
});

final currentAttendanceIdProvider = StateProvider<int>((ref) => 0);

final attendanceStreamProvider = StreamProvider.autoDispose
    .family<String?, AttendanceType>((ref, type) {
      final attendanceRepository = ref.watch(attendanceRepositoryProvider);

      final currentAttendanceId = ref.watch(currentAttendanceIdProvider);

      return attendanceRepository.watchAttendance(currentAttendanceId, type);
    });

final attendanceControllerProvider = AsyncNotifierProvider.autoDispose
    .family<AttendanceController, void, AttendanceType>(
      AttendanceController.new,
    );

final markerProvider = StateProvider<Set<Marker>>((ref) => {});
