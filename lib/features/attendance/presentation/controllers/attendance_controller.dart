import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presen_app/core/system/app_system.dart';
import 'package:presen_app/features/attendance/domain/entities/attendance.dart';
import 'package:presen_app/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:presen_app/features/attendance/presentation/providers/attendance_provider.dart';

class AttendanceController
    extends AutoDisposeFamilyAsyncNotifier<void, AttendanceType> {
  late final IAttendanceRepository _attendanceRepository;

  late final AttendanceType _type;

  @override
  FutureOr<void> build(AttendanceType type) {
    _attendanceRepository = ref.read(attendanceRepositoryProvider);

    _type = type;
  }

  Future<void> attendance(Attendance attendance) async {
    state = const AsyncValue.loading();

    await Future.delayed(const Duration(seconds: 1));

    state = await AsyncValue.guard(() async {
      final currentPresenId = await AppSystem.getCurrentPresenId();

      final userId = await AppSystem.getCurrentId();

      final id = await _attendanceRepository.attendance(
        id: currentPresenId,
        userId: userId,
        type: _type,
        attendance: attendance,
      );

      await AppSystem.setCurrentPresenId(id);

      ref.read(currentAttendanceIdProvider.notifier).state = id;
    });
  }
}
