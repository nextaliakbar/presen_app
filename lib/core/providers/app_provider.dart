import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:presen_app/core/database/app_database.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

final currentIsLoggedInProvider = StateProvider<bool>((ref) => false);

final currentIdProvider = StateProvider<int>((ref) => 0);

final currentImagePathProvider = StateProvider<String?>((ref) => null);

final currentNameProvider = StateProvider<String?>((ref) => null);

final currentPositionProvider = StateProvider<String?>((ref) => null);

final currentLocationProvider = StateProvider<Position?>((ref) => null);
