import 'package:flutter/material.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:presen_app/core/constant/app_font_size.dart';
import 'package:sizer/sizer.dart';

class CustomBottomBar extends StatelessWidget {
  final int currentIndex;

  final void Function(int) onTap;

  const CustomBottomBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8.5.h,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildNavItem(
            icon: Icons.history_rounded,
            label: 'Riwayat',
            isActive: currentIndex == 0,
            index: 0,
          ),
          _buildNavItem(
            icon: Icons.fingerprint_rounded,
            label: 'Kehadiran',
            isActive: currentIndex == 1,
            index: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isActive,
    required int index,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? AppColor.actionTeal : AppColor.textSecondary,
            ),
            SizedBox(height: 0.75.h),
            Text(
              label,
              style: TextStyle(
                fontSize: AppFontSize.small.sp,
                color: isActive ? AppColor.actionTeal : AppColor.textSecondary,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
