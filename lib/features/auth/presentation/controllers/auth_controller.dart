import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presen_app/core/errors/custom_exceptions.dart';
import 'package:presen_app/core/providers/app_provider.dart';
import 'package:presen_app/core/system/app_system.dart';
import 'package:presen_app/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:presen_app/features/auth/domain/entities/auth.dart';
import 'package:presen_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:presen_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:presen_app/features/history/domain/repositories/history_repository.dart';
import 'package:presen_app/features/history/presentation/providers/history_provider.dart';

class AuthController extends AutoDisposeAsyncNotifier<void> {
  late final IAuthRepository _authRepository;

  late final IHistoryRepository _historyRepository;

  @override
  FutureOr<void> build() {
    _authRepository = ref.read(authRepositoryProvider);
    _historyRepository = ref.read(historyRepositoryProvider);
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();

    await Future.delayed(const Duration(seconds: 1));

    state = await AsyncValue.guard(() async {
      final user = await _authRepository.login(email, password);

      if (user == null) throw AccountNotFoundException();

      final id = await _historyRepository.fetchAttendanceId(user.id);

      await Future.wait([
        AppSystem.setIsLoggedIn(),
        AppSystem.setCurrentId(user.id),
        AppSystem.setCurrentImagePath(user.image),
        AppSystem.setCurrentName(user.name),
        AppSystem.setCurrentPosition(user.position),
        AppSystem.setCurrentPresenId(id),
      ]);

      ref.read(currentIsLoggedInProvider.notifier).state = true;

      ref.read(currentIdProvider.notifier).state = user.id;

      ref.read(currentImagePathProvider.notifier).state = user.image;

      ref.read(currentNameProvider.notifier).state = user.name;

      ref.read(currentPositionProvider.notifier).state = user.position;

      ref.read(currentAttendanceIdProvider.notifier).state = id;
    });
  }

  Future<void> register(RegisterUser user) async {
    state = const AsyncValue.loading();

    await Future.delayed(const Duration(seconds: 1));

    state = await AsyncValue.guard(() async {
      final emailExists = await _authRepository.emailExists(user.email);

      if (emailExists) throw EmailExistsException();

      await _authRepository.register(user);

      await login(user.email, user.password);
    });
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();

    await Future.delayed(const Duration(seconds: 1));

    state = await AsyncValue.guard(() async {
      await AppSystem.clear();

      ref.invalidate(currentIsLoggedInProvider);

      ref.invalidate(currentImagePathProvider);

      ref.invalidate(currentNameProvider);

      ref.invalidate(currentPositionProvider);

      ref.invalidate(currentAttendanceIdProvider);

      ref.invalidate(markerProvider);
    });
  }
}
