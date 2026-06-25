import 'package:flutter/material.dart';
import 'package:presen_app/core/constant/app_font_size.dart';
import 'package:sizer/sizer.dart';

class CustomToast {
  static void showSuccess(BuildContext context, String message) => _show(
    context: context,
    backgroundColor: const Color(0xFF0D9488),
    icon: Icons.check_circle_outline_rounded,
    message: message,
  );

  static void showError(BuildContext context, String message) => _show(
    context: context,
    backgroundColor: const Color(0xFFBA1A1A),
    icon: Icons.error_outline_rounded,
    message: message,
  );

  static void _show({
    required BuildContext context,
    required Color backgroundColor,
    required IconData icon,
    required String message,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 2.h,
        left: 5.w,
        right: 5.w,
        child: Material(
          color: Colors.transparent,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, -20 * (1 - value)),
                child: Opacity(opacity: value, child: child),
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(2.w),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(icon, color: Colors.white, size: 6.w),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(
                        fontSize: AppFontSize.medium.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(const Duration(seconds: 3), () {
      if (overlayEntry.mounted) {
        overlayEntry.remove();
      }
    });
  }
}
