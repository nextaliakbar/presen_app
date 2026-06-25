import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:presen_app/core/constant/app_asset.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:presen_app/core/constant/app_font_size.dart';
import 'package:presen_app/core/providers/app_provider.dart';
import 'package:presen_app/core/router/app_route.dart';
import 'package:presen_app/core/system/app_system.dart';
import 'package:presen_app/core/widgets/custom_button.dart';
import 'package:presen_app/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:sizer/sizer.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<Offset> _animation;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, 0.1),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _instance();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _instance() async {
    setState(() {
      _isLoading = true;
    });

    final isLoggedIn = await AppSystem.isLoggedIn();

    if (isLoggedIn) {
      ref.read(currentIsLoggedInProvider.notifier).state = isLoggedIn;

      final currentId = await AppSystem.getCurrentId();

      final currentImage = await AppSystem.getCurrentImagePath();

      final currentName = await AppSystem.getCurrentName();

      final currentPosition = await AppSystem.getCurrentPosition();

      final currentAttendanceId = await AppSystem.getCurrentPresenId();

      ref.read(currentIdProvider.notifier).state = currentId;

      ref.read(currentImagePathProvider.notifier).state = currentImage;

      ref.read(currentNameProvider.notifier).state = currentName;

      ref.read(currentPositionProvider.notifier).state = currentPosition;

      ref.read(currentAttendanceIdProvider.notifier).state =
          currentAttendanceId;
    }
    await Future.delayed(const Duration(seconds: 3));

    context.goNamed(AppRoute.attendanceScreen);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      right: false,
      left: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColor.gradientTop, AppColor.gradientBottom],
              stops: const [0.0, 0.4],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w),
            child: Column(
              children: [
                SizedBox(height: 8.h),

                SlideTransition(
                  position: _animation,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: AppColor.primarySlate,
                          borderRadius: BorderRadius.circular(2.w),
                        ),
                        child: Icon(
                          Icons.assignment_ind_rounded,
                          color: Colors.white,
                          size: 7.5.w,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        'PRESEN APP',
                        style: TextStyle(
                          fontSize: AppFontSize.large.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColor.primarySlate,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                Container(
                  height: MediaQuery.of(context).size.height * 0.35,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.w),
                    image: const DecorationImage(
                      image: AssetImage(AppAsset.people),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                const Spacer(),

                Text(
                  'Lakukan Presensi\nDengan Mudah',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: (AppFontSize.large + 6).sp,
                    fontWeight: FontWeight.w700,
                    color: AppColor.primarySlate,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 2.h),

                Text(
                  'Kelola kehadiran anda secara profesional dengan satu ketukan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSize.medium.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textSecondary,
                    height: 1.5,
                  ),
                ),

                SizedBox(height: 2.h),

                CustomButton(
                  isLoading: _isLoading,
                  backgroundColor: AppColor.actionTeal,
                  onPressed: () => context.goNamed(AppRoute.signinScreen),
                  text: 'Mulai',
                  icon: Icons.arrow_forward_rounded,
                ),

                SizedBox(height: 2.h),

                Text(
                  'Version 2.4.0 • Enterprise Ready',
                  style: TextStyle(
                    fontSize: AppFontSize.small.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade500,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 3.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
