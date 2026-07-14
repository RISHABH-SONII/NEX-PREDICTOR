import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nexpredictor/theme/app_colors.dart';
import 'package:nexpredictor/theme/app_screen.dart';

class StatsItem extends StatelessWidget {
  static const double _desktopBreakpoint = 1024;
  final IconData icon;
  final String value;
  final String label;
  final Color iconBgColor;
  final Color iconColor;
  final bool showDivider;

  const StatsItem({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.iconBgColor,
    required this.iconColor,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = AppScreen.width;
    final isDesktop = screenWidth >= _desktopBreakpoint;

    final labelFont = isDesktop ? 8.sp : 34.sp;
    final valueFont = isDesktop ? 16.sp : 48.sp;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          width: isDesktop ? 60.w : 122.w,
          height: isDesktop ? 64.h : 42.h,
          decoration: BoxDecoration(
            color: iconBgColor.withOpacity(0.9),
            border: Border.all(color: AppColors.black26.withOpacity(0.1), width: 1),
            borderRadius: BorderRadius.circular(isDesktop ? 16.r : 28.sp),
          ),
          child: Icon(icon, color: iconColor, size: isDesktop ? 28.sp : 72.sp),
        ),

        SizedBox(width: isDesktop ? 8.w : 16.w),

        /// TEXTS
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: valueFont,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1,
                ),
              ),

              SizedBox(height: isDesktop ? 2.h : 6.h),

              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: labelFont,
                  fontWeight: FontWeight.w500,
                  color: AppColors.gray500,
                ),
              ),
            ],
          ),
        ),

        if (showDivider)
          Row(
            children: [
              SizedBox(
                width: 1.5,
                height: isDesktop ? 32.sp : 122.sp,
                child: const VerticalDivider(width: 0.9, color: AppColors.blueAccent),
              ),
              SizedBox(width: 44.sp),
            ],
          ),
      ],
    );
  }
}
