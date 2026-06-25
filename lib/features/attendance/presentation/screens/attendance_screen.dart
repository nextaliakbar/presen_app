import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:marquee/marquee.dart';
import 'package:presen_app/core/components/custom_app_bar.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:presen_app/core/constant/app_config.dart';
import 'package:presen_app/core/constant/app_font_size.dart';
import 'package:presen_app/core/providers/app_provider.dart';
import 'package:presen_app/core/router/app_route.dart';
import 'package:presen_app/core/utils/log_message.dart';
import 'package:presen_app/core/utils/marker_service.dart';
import 'package:presen_app/core/widgets/custom_toast.dart';
import 'package:presen_app/features/attendance/domain/entities/attendance.dart';
import 'package:presen_app/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:sizer/sizer.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  String _currentTime = '';

  String _currentDate = '';

  late Timer _timer;

  final _mapController = Completer<GoogleMapController>();

  String _currentAddress = 'Mencari lokasi... ';

  BitmapDescriptor? _profileMarkerIcon;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTime();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initLocationAndMarker();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _updateTime() {
    final DateTime now = DateTime.now();
    setState(() {
      _currentTime = DateFormat('HH:mm:ss').format(now);
      _currentDate = DateFormat('EEEE, d MMMM yyyy').format(now);
    });
  }

  Future<void> _initLocationAndMarker() async {
    await _checkLocationPermission();

    final currentImagePath = ref.read(currentImagePathProvider);

    _profileMarkerIcon = await createProfileMarker(currentImagePath);

    await _getCurrentLocation();
  }

  Future<void> _checkLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
  }

  Future<void> _getCurrentLocation() async {
    final location = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    ref.read(currentLocationProvider.notifier).state = location;

    final markers = ref.read(markerProvider);

    if (_profileMarkerIcon != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: LatLng(location.latitude, location.longitude),
          icon: _profileMarkerIcon!,
          infoWindow: const InfoWindow(title: 'Lokasi Anda Saat Ini'),
        ),
      );
    }

    try {
      final placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );

      final place = placemarks[0];

      _currentAddress =
          '${place.street}, ${place.subLocality}, ${place.locality}, ${place.subAdministrativeArea}, ${place.postalCode}';
    } catch (e, st) {
      LogMessage.log.e(
        'Gagal mendapatkan alamat: $e',
        error: e,
        stackTrace: st,
      );
      _currentAddress = "Alamat lokasi tidak ditemukan.";
    }

    final controller = await _mapController.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(location.latitude, location.longitude),
          zoom: 17.0,
        ),
      ),
    );
  }

  Future<void> _openFullScreenMap() async {
    final currentLocation = ref.read(currentLocationProvider);

    if (currentLocation == null) return;

    final markers = ref.read(markerProvider);

    context.pushNamed(
      AppRoute.fullMapScreen,
      extra: {
        'initial_location': currentLocation,
        'markers': markers,
        'on_pressed': _getCurrentLocation,
      },
    );
  }

  Future<void> _attendance(AttendanceType type) async {
    final currentIsLoggedIn = ref.read(currentIsLoggedInProvider);

    if (!currentIsLoggedIn) {
      CustomToast.showError(context, 'Masuk terlebih dahulu');
      return;
    }

    final attendanceExists = await ref
        .read(attendanceRepositoryProvider)
        .attendanceExists(type);

    if (attendanceExists) {
      CustomToast.showError(
        context,
        'Sudah melakukan ${type == AttendanceType.check_in ? 'check in' : 'check out'}',
      );
      return;
    }

    final currentTime = DateTime.now();

    final hour = currentTime.hour;

    final minute = currentTime.minute;

    if (type == AttendanceType.check_in &&
        (hour < AppConfig.startHourCheckIn ||
            (hour == AppConfig.startHourCheckIn &&
                minute < AppConfig.startMinuteCheckIn))) {
      CustomToast.showError(context, 'Belum waktunya check in');
      return;
    }

    if (type == AttendanceType.check_in &&
        hour >= AppConfig.startHourCheckOut) {
      CustomToast.showError(context, 'Check in sudah tidak tersedia');
      return;
    }

    if (type == AttendanceType.check_out &&
        hour < AppConfig.startHourCheckOut) {
      CustomToast.showError(context, 'Belum waktunya check out');
      return;
    }

    await _getCurrentLocation();

    final currentLocation = ref.read(currentLocationProvider);

    if (currentLocation == null) {
      CustomToast.showError(context, 'Tidak dapat mengambil lokasimu');
      return;
    }

    final attendance = Attendance(
      time: currentTime,
      latitude: currentLocation.latitude,
      longitude: currentLocation.longitude,
      loction: _currentAddress,
    );

    await ref
        .read(attendanceControllerProvider(type).notifier)
        .attendance(attendance);
  }

  @override
  Widget build(BuildContext context) {
    final currentIsLoggedIn = ref.watch(currentIsLoggedInProvider);

    final currentLocation = ref.watch(currentLocationProvider);

    final markers = ref.watch(markerProvider);

    final checkInAsync = ref.watch(
      attendanceStreamProvider(AttendanceType.check_in),
    );

    final checkIn = checkInAsync.when(
      data: (c) {
        if (c == null) return 'BELUM SAATNYA\nMELAKUKAN CHECK IN';

        return 'SUDAH DILAKUKAN\nPADA PUKUL $c WIB';
      },
      error: (_, __) => 'ERROR',
      loading: () => '...',
    );

    final isCheckInDone = checkInAsync.valueOrNull != null;

    final checkOutAsync = ref.watch(
      attendanceStreamProvider(AttendanceType.check_out),
    );

    final checkOut = checkOutAsync.when(
      data: (c) {
        if (c == null) return 'BELUM SAATNYA\nMELAKUKAN CHECK OUT';

        return 'SUDAH DILAKUKAN\nPADA PUKUL $c WIB';
      },
      error: (_, __) => 'ERROR',
      loading: () => '...',
    );

    final isCheckOutDone = checkOutAsync.valueOrNull != null;

    ref.listen(attendanceControllerProvider(AttendanceType.check_in), (
      prev,
      next,
    ) {
      next.when(
        data: (_) => CustomToast.showSuccess(context, 'Check in berhasil'),
        error: (e, st) =>
            LogMessage.log.e(e.toString(), error: e, stackTrace: st),
        loading: () => LogMessage.log.i('Loading check in'),
      );
    });

    final checkInController = ref.watch(
      attendanceControllerProvider(AttendanceType.check_in),
    );

    ref.listen(attendanceControllerProvider(AttendanceType.check_out), (
      prev,
      next,
    ) {
      next.when(
        data: (_) => CustomToast.showSuccess(context, 'Check out berhasil'),
        error: (e, st) =>
            LogMessage.log.e(e.toString(), error: e, stackTrace: st),
        loading: () => LogMessage.log.i('Loading check out'),
      );
    });

    final title = currentIsLoggedIn
        ? (isCheckInDone && isCheckOutDone
              ? 'Presensi Selesai'
              : 'Anda Belum Melakukan ${isCheckInDone ? 'Check Out' : 'Check In'}')
        : 'Masuk Untuk Melakukan Presensi';

    final checkOutController = ref.watch(
      attendanceControllerProvider(AttendanceType.check_out),
    );

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColor.gradientTop, AppColor.gradientBottom],
          stops: const [0.0, 0.4],
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Column(
            children: [
              SizedBox(height: 5.h),

              const CustomAppBar(),

              Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(4.w),
                      border: Border.all(color: Colors.white),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _currentDate,
                          style: TextStyle(
                            color: AppColor.textSecondary,
                            fontWeight: FontWeight.w500,
                            fontSize: AppFontSize.small.sp,
                          ),
                        ),
                        SizedBox(height: 0.25.h),
                        Text(
                          '$_currentTime WIB',
                          style: TextStyle(
                            color: AppColor.primarySlate,
                            fontWeight: FontWeight.w800,
                            fontSize: (AppFontSize.large).sp,
                            letterSpacing: -1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 2.5.h),

                  Container(
                    height: 35.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6.w),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.primarySlate.withOpacity(0.04),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6.w),
                          child: currentLocation == null
                              ? Center(
                                  child: CircularProgressIndicator(
                                    color: AppColor.actionTeal,
                                    strokeWidth: 0.75.w,
                                  ),
                                )
                              : GoogleMap(
                                  mapType: MapType.normal,
                                  initialCameraPosition: CameraPosition(
                                    target: LatLng(
                                      currentLocation.latitude,
                                      currentLocation.longitude,
                                    ),
                                    zoom: 17.0,
                                  ),
                                  markers: markers,
                                  myLocationEnabled: true,
                                  myLocationButtonEnabled: false,
                                  zoomControlsEnabled: false,
                                  onMapCreated:
                                      (GoogleMapController controller) {
                                        _mapController.complete(controller);
                                      },
                                ),
                        ),
                        Positioned(
                          bottom: 4.w,
                          left: 4.w,
                          child: Row(
                            children: [
                              FloatingActionButton(
                                heroTag: 'btn_fullscreen',
                                mini: true,
                                backgroundColor: AppColor.primarySlate,
                                foregroundColor: Colors.white,
                                onPressed: _openFullScreenMap,
                                child: Icon(
                                  Icons.fullscreen_rounded,
                                  size: 5.w,
                                ),
                              ),
                              FloatingActionButton(
                                heroTag: 'btn_location',
                                mini: true,
                                backgroundColor: Colors.white,
                                foregroundColor: AppColor.primarySlate,
                                onPressed: _getCurrentLocation,
                                child: Icon(
                                  Icons.my_location_rounded,
                                  size: 5.w,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 2.5.h),

                  Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFDAD6).withOpacity(0.3),
                      borderRadius: BorderRadius.circular(3.w),
                      border: Border.all(color: const Color(0xFFFFDAD6)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.notifications_active_outlined,
                          color: Color(0xFFBA1A1A),
                          size: 5.w,
                        ),
                        SizedBox(width: 3.w),

                        Expanded(
                          child: SizedBox(
                            height: 2.5.h,
                            child: Marquee(
                              text: AppConfig.news,
                              style: TextStyle(
                                fontSize: AppFontSize.medium.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFBA1A1A),
                              ),
                              scrollAxis: Axis.horizontal,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              blankSpace: 60.0,
                              velocity: 40.0,
                              pauseAfterRound: const Duration(seconds: 1),
                              startPadding: 0.0,
                              accelerationDuration: const Duration(seconds: 1),
                              accelerationCurve: Curves.linear,
                              decelerationDuration: const Duration(
                                milliseconds: 500,
                              ),
                              decelerationCurve: Curves.easeOut,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 3.h),

                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: (AppFontSize.large + 4).sp,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primarySlate,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 0.75.h),
                  Text(
                    'Lokasi Saat Ini',
                    style: TextStyle(
                      fontSize: AppFontSize.medium.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColor.actionTeal,
                    ),
                  ),
                  SizedBox(height: 0.75.h),
                  Text(
                    _currentAddress,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColor.textSecondary,
                      fontSize: AppFontSize.medium.sp,
                    ),
                  ),

                  SizedBox(height: 3.h),

                  Row(
                    children: [
                      Expanded(
                        child: _buildActionTile(
                          processing: checkInController.isLoading,
                          title: 'Check In',
                          subtitle: checkIn,
                          icon: Icons.login_rounded,
                          isDone: isCheckInDone,
                          onTap: () => _attendance(AttendanceType.check_in),
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: _buildActionTile(
                          processing: checkOutController.isLoading,
                          title: 'Check Out',
                          subtitle: checkOut,
                          icon: Icons.logout_rounded,
                          isDone: isCheckOutDone,
                          onTap: () => _attendance(AttendanceType.check_out),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required bool processing,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDone,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(5.w),
        decoration: BoxDecoration(
          color: isDone ? Colors.grey[100] : AppColor.actionTeal,
          borderRadius: BorderRadius.circular(5.w),
        ),
        child: Column(
          children: [
            if (processing) ...[
              SizedBox(height: 5.25.h),

              CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 0.75.w,
              ),

              SizedBox(height: 5.25.h),
            ] else ...[
              Icon(
                icon,
                color: isDone ? Colors.grey[400] : Colors.white,
                size: 8.w,
              ),
              SizedBox(height: 1.5.h),
              Text(
                title,
                style: TextStyle(
                  color: isDone ? Colors.grey[500] : Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: AppFontSize.medium.sp,
                ),
              ),
              SizedBox(height: 0.75.h),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDone
                      ? Colors.grey[500]
                      : Colors.white.withOpacity(0.8),
                  fontSize: AppFontSize.small.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
