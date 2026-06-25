import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presen_app/core/providers/app_provider.dart';
import 'package:presen_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:presen_app/features/auth/presentation/controllers/auth_controller.dart';

final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  final appDatabase = ref.watch(appDatabaseProvider);

  return AuthRepositoryImpl(appDatabase);
});

final authControllerProvider =
    AsyncNotifierProvider.autoDispose<AuthController, void>(AuthController.new);
