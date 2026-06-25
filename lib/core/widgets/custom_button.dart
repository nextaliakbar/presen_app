import 'package:flutter/material.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:presen_app/core/constant/app_font_size.dart';
import 'package:sizer/sizer.dart';

class CustomButton extends StatelessWidget {
  final bool isLoading;
  final Color processColor;
  final Color backgroundColor;
  final VoidCallback onPressed;
  final String text;
  final IconData? icon;

  const CustomButton({
    super.key,
    this.isLoading = false,
    this.processColor = AppColor.primarySlate,
    required this.backgroundColor,
    required this.onPressed,
    required this.text,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? Center(
            child: SizedBox(
              width: 5.w,
              height: 5.w,
              child: CircularProgressIndicator(
                color: processColor,
                strokeWidth: 0.75.w,
              ),
            ),
          )
        : SizedBox(
            width: double.infinity,
            height: 7.h,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: backgroundColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(3.w),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: AppFontSize.medium.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),

                  if (icon != null) ...[
                    SizedBox(width: 2.5.w),
                    Icon(icon, color: Colors.white, size: 5.w),
                  ],
                ],
              ),
            ),
          );
  }
}
