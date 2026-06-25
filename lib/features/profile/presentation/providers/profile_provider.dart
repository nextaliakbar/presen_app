import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presen_app/core/providers/app_provider.dart';
import 'package:presen_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:presen_app/features/profile/presentation/controllers/profile_controller.dart';

final profileRepositoryProvider = Provider<IProfileRepository>((ref) {
  final appDatabase = ref.watch(appDatabaseProvider);

  return ProfileRepositoryImpl(appDatabase);
});

final profileControllerProvider =
    AsyncNotifierProvider.autoDispose<ProfileController, void>(
      ProfileController.new,
    );