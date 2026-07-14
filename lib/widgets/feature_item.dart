import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nexpredictor/theme/app_colors.dart';
import 'package:nexpredictor/theme/app_screen.dart';

class FeatureItem extends StatelessWidget {
  const FeatureItem({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.iconBgColor,
    required this.iconColor,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color iconBgColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    const double desktopBreakpoint = 1024;
    final screenWidth = AppScreen.width;
    final isDesktop = screenWidth >= desktopBreakpoint;
    final isTablet = screenWidth >= 768 && screenWidth < desktopBreakpoint;

    return Container(
      alignment: Alignment.center,
      height: isDesktop ? 160.h : isTablet ? 260.h : 248.h,
      width: isDesktop ? 160.w : isTablet ? 280.w : 248.w,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 8.sp : 38.w,
        vertical: isDesktop ? 8.sp : 12.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.panelBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          isDesktop || isTablet
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: iconBgColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: iconColor, size: 24),
                    ),
                    SizedBox(width: 12.sp),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 2.sp),
                      width: double.infinity,
                      height: 48.h,
                      decoration: BoxDecoration(
                        color: iconBgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: iconColor, size: 32.h),
                    ),

                    SizedBox(height: 12.h),

                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 42.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),

          SizedBox(height: 12.h),

          /// DESCRIPTION
          Expanded(
            child: Text(
              description,
              textAlign: TextAlign.start,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isDesktop ? 10.sp : isTablet ? 22.sp : 30.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.gray500,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
