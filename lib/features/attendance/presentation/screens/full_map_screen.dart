// --- SCREEN BARU UNTUK FULL SCREEN MAP ---
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:sizer/sizer.dart';

class FullMapScreen extends StatelessWidget {
  final Position initialLocation;

  final Set<Marker> markers;

  final VoidCallback onPressed;

  const FullMapScreen({
    super.key,
    required this.initialLocation,
    required this.markers,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: CameraPosition(
              target: LatLng(
                initialLocation.latitude,
                initialLocation.longitude,
              ),
              zoom: 18.0,
            ),
            markers: markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: FloatingActionButton(
                mini: true,
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                onPressed: () => context.pop(),
                child: Icon(Icons.close_rounded, size: 5.w),
              ),
            ),
          ),

          Positioned(
            bottom: 5.h,
            right: 5.w,
            child: FloatingActionButton(
              heroTag: 'btn_location_fullmap',
              backgroundColor: Colors.white,
              foregroundColor: AppColor.primarySlate,
              onPressed: onPressed,
              child: Icon(Icons.my_location_rounded, size: 5.w),
            ),
          ),
        ],
      ),
    );
  }
}
