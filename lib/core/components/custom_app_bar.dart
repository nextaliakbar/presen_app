import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:presen_app/core/constant/app_font_size.dart';
import 'package:presen_app/core/providers/app_provider.dart';
import 'package:presen_app/core/router/app_route.dart';
import 'package:presen_app/core/system/app_system.dart';
import 'package:presen_app/core/utils/log_message.dart';
import 'package:presen_app/core/widgets/custom_toast.dart';
import 'package:presen_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:presen_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:sizer/sizer.dart';

class CustomAppBar extends ConsumerWidget {
  const CustomAppBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIsLoggedIn = ref.watch(currentIsLoggedInProvider);

    final currentImagePath = ref.watch(currentImagePathProvider);

    final currentName = ref.watch(currentNameProvider);

    final currentPosition = ref.watch(currentPositionProvider);

    final imageFile = File(currentImagePath ?? '');

    final authController = ref.watch(authControllerProvider);

    final isLoading = authController.isLoading;

    ref.listen(authControllerProvider, (prev, next) {
      next.when(
        data: (_) => CustomToast.showSuccess(context, 'Berhasil keluar'),
        error: (e, st) {
          LogMessage.log.e(e.toString(), error: e, stackTrace: st);
          CustomToast.showError(context, 'Terjadi kesalahan');
        },
        loading: () => LogMessage.log.i('Loading logout'),
      );
    });

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.w),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () async {
                final isLoggedIn = await AppSystem.isLoggedIn();

                if (!isLoggedIn) return;

                final id = await AppSystem.getCurrentId();

                final profile = await ref
                    .read(profileRepositoryProvider)
                    .fetchProfile(id);

                if (profile == null) {
                  CustomToast.showError(
                    context,
                    'Terjadi kesalahan, login ulang',
                  );
                  return;
                }

                context.pushNamed(AppRoute.profileScreen, extra: profile);
              },
              child: Row(
                children: [
                  imageFile.existsSync()
                      ? CircleAvatar(
                          radius: 7.w,
                          backgroundImage: FileImage(imageFile),
                        )
                      : CircleAvatar(
                          radius: 7.w,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.person_rounded,
                            size: 10.w,
                            color: Colors.grey.shade300,
                          ),
                        ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: currentIsLoggedIn
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentName ?? 'Tamu',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: AppFontSize.medium.sp,
                            color: AppColor.primarySlate,
                          ),
                        ),

                        if (currentIsLoggedIn)
                          Text(
                            currentPosition!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSize.small.sp,
                              color: AppColor.textSecondary,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.5,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (currentIsLoggedIn)
            IconButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      await ref.read(authControllerProvider.notifier).logout();
                    },
              icon: isLoading
                  ? SizedBox(
                      width: 7.w,
                      height: 7.w,
                      child: CircularProgressIndicator(
                        color: AppColor.primarySlate,
                        strokeWidth: 0.75.w,
                      ),
                    )
                  : Icon(
                      Icons.logout_rounded,
                      color: AppColor.primarySlate,
                      size: 7.w,
                    ),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                padding: EdgeInsets.all(2.5.w),
              ),
            )
          else
            ElevatedButton.icon(
              onPressed: () => context.goNamed(AppRoute.signinScreen),
              icon: Icon(Icons.login_rounded, size: 5.w, color: Colors.white),
              label: Text(
                'Masuk',
                style: TextStyle(
                  fontSize: AppFontSize.medium.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.actionTeal,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2.w),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
