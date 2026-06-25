import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:presen_app/core/providers/app_provider.dart';
import 'package:presen_app/core/system/app_system.dart';
import 'package:presen_app/core/utils/marker_service.dart';
import 'package:presen_app/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:presen_app/features/profile/domain/entities/profile.dart';
import 'package:presen_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:presen_app/features/profile/presentation/providers/profile_provider.dart';

class ProfileController extends AutoDisposeAsyncNotifier<void> {
  late final IProfileRepository _profileRepository;

  @override
  FutureOr<void> build() {
    _profileRepository = ref.read(profileRepositoryProvider);
  }

  Future<void> saveProfile(UpsertProfile profile) async {
    state = const AsyncValue.loading();

    await Future.delayed(const Duration(seconds: 1));

    state = await AsyncValue.guard(() async {
      await _profileRepository.saveProfile(profile);

      await Future.wait([
        AppSystem.setCurrentImagePath(profile.imagePath),
        AppSystem.setCurrentName(profile.name),
        AppSystem.setCurrentPosition(profile.position),
      ]);

      ref.read(currentImagePathProvider.notifier).state = profile.imagePath;

      ref.read(currentNameProvider.notifier).state = profile.name;

      ref.read(currentPositionProvider.notifier).state = profile.position;

      final markers = ref.read(markerProvider);

      final profileMarkerIcon = await createProfileMarker(profile.imagePath);

      if (profileMarkerIcon != null) {
        if (markers.isNotEmpty) {
          final marker = markers.firstWhere(
            (m) => m.markerId == const MarkerId('current_location'),
          );

          markers.clear();

          markers.add(marker.copyWith(iconParam: profileMarkerIcon));
        } else {
          final currentLocation = ref.read(currentLocationProvider);

          if (currentLocation != null)
            markers.add(
              Marker(
                markerId: const MarkerId('current_location'),
                position: LatLng(
                  currentLocation.latitude,
                  currentLocation.longitude,
                ),
                icon: profileMarkerIcon,
                infoWindow: const InfoWindow(title: 'Lokasi Anda Saat Ini'),
              ),
            );
        }
      } else {
        markers.clear();
      }

      ref.read(markerProvider.notifier).state = markers;
    });
  }
}
