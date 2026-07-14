import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nexpredictor/theme/app_colors.dart';
import 'package:nexpredictor/theme/app_strings.dart';
import 'package:nexpredictor/widgets/app_logo_common.dart';
import 'package:nexpredictor/widgets/background_image_wrapper.dart';
import 'package:nexpredictor/widgets/feature_item.dart';
import 'package:nexpredictor/widgets/nex_predictor_signup_form_widget.dart';
import 'package:nexpredictor/widgets/stats_item.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  Future<void> _handlePostSignup(String name, String email, String password) async {
    if (!mounted) return;
    // Registration was successful and session was established, route to startup-router
    Navigator.of(context).pushReplacementNamed('/startup-router');
  }

  void _switchToLogin() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: _SignupResponsiveLayout(
        onPostSignup: _handlePostSignup,
        onSwitchToLogin: _switchToLogin,
      ),
    );
  }
}

// Responsive layout — shared shell for desktop/mobile
class _SignupResponsiveLayout extends StatefulWidget {
  final Future<void> Function(String name, String email, String password) onPostSignup;
  final VoidCallback onSwitchToLogin;

  const _SignupResponsiveLayout({
    required this.onPostSignup,
    required this.onSwitchToLogin,
  });

  @override
  State<_SignupResponsiveLayout> createState() => _SignupResponsiveLayoutState();
}

class _SignupResponsiveLayoutState extends State<_SignupResponsiveLayout> {
  void _openMobileDrawer(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppStrings.authBarrierLabel,
      barrierColor: AppColors.black54,
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (_, __, ___) => const SizedBox.shrink(),
      transitionBuilder: (ctx, animation, secondaryAnimation, child) {
        final slide = Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

        return Align(
          alignment: Alignment.centerRight,
          child: SlideTransition(
            position: slide,
            child: Material(
              color: AppColors.transparent,
              child: StatefulBuilder(
                builder: (context, setModalState) {
                  return _MobileSignupDrawerBody(
                    onPostSignup: (name, email, password) async {
                      Navigator.of(ctx).pop(); // Close drawer
                      await widget.onPostSignup(name, email, password);
                    },
                    onSwitchToLogin: () {
                      Navigator.of(ctx).pop(); // Close drawer
                      widget.onSwitchToLogin();
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;

        if (isDesktop) {
          return Row(
            children: [
              // LEFT animated hero content
              Expanded(
                flex: 65,
                child: ResponsiveBackgroundWrapper(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: const _SignupHeroContent(),
                  ),
                ),
              ),

              // RIGHT — animated form card
              Expanded(
                flex: 35,
                child: Container(
                  color: AppColors.white,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                      child: NexPredictorSignupFormWidget(
                        onSignup: widget.onPostSignup,
                        onLogin: widget.onSwitchToLogin,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        } else {
          // Mobile / tablet — hero page with hamburger menu
          return ResponsiveBackgroundWrapper(
            showLogo: false,
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  /// TOP LOGO + MENU
                  Padding(
                    padding: EdgeInsets.only(bottom: 16.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const AppLogo(),
                        IconButton(
                          icon: const Icon(
                            Icons.menu,
                            color: AppColors.textPrimary,
                            size: 28,
                          ),
                          onPressed: () => _openMobileDrawer(context),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: const _SignupHeroContent(),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      },
    );
  }
}

// Mobile drawer body
class _MobileSignupDrawerBody extends StatelessWidget {
  final Future<void> Function(String name, String email, String password) onPostSignup;
  final VoidCallback onSwitchToLogin;

  const _MobileSignupDrawerBody({
    required this.onPostSignup,
    required this.onSwitchToLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: double.infinity,
      color: AppColors.white,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                ),

                NexPredictorSignupFormWidget(
                  onSignup: onPostSignup,
                  onLogin: onSwitchToLogin,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// HERO CONTENT — Signup variant
class _SignupHeroContent extends StatelessWidget {
  const _SignupHeroContent();

  static const double _desktopBreakpoint = 1024;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= _desktopBreakpoint;
    final isTablet = screenWidth >= 768 && screenWidth < _desktopBreakpoint;
    final titleSize = isDesktop ? 42.0 : (isTablet ? 42.0 : 32.0);
    final descSize = isDesktop ? 16.0 : 12.0;

    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: isDesktop ? MediaQuery.of(context).size.height - 100.h : 0),
        child: Column(
          mainAxisAlignment: isDesktop
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: isDesktop ? 48.h : 32.h),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.15,
                    ),
                    children: const [
                      TextSpan(text: AppStrings.joinThe),
                      TextSpan(
                        text: AppStrings.nexScholars, // Rebranded to NexPredictor
                        style: TextStyle(color: AppColors.gold),
                      ),
                      TextSpan(text: AppStrings.faculty),
                    ],
                  ),
                ),
                SizedBox(height: isDesktop ? 20 : 14.h),
                Container(
                  width: isDesktop ? 60.w : 240.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                SizedBox(height: isDesktop ? 28 : 18.h),
                SizedBox(
                  width: isDesktop ? screenWidth * 0.18 : screenWidth * 0.58,
                  child: Text(
                    AppStrings.signupHeroSubtitle,
                    style: TextStyle(
                      fontSize: descSize,
                      color: AppColors.textSecondary,
                      height: 1.8,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isDesktop ? 60.h : 240.h),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: FeatureItem(
                        icon: Icons.menu_book_rounded,
                        title: AppStrings.featureQualityEducation,
                        description: AppStrings.featureQualityEducationDesc,
                        iconBgColor: AppColors.goldSoft,
                        iconColor: AppColors.gold,
                      ),
                    ),
                    SizedBox(width: 28.w),
                    Expanded(
                      child: FeatureItem(
                        icon: Icons.groups_rounded,
                        title: AppStrings.featureExpertMentors,
                        description: AppStrings.featureExpertMentorsDesc,
                        iconBgColor: AppColors.softBlue,
                        iconColor: AppColors.blueAccent,
                      ),
                    ),
                    SizedBox(width: 28.w),
                    Expanded(
                      child: FeatureItem(
                        icon: Icons.verified_user_outlined,
                        title: AppStrings.featureTrustedPlatform,
                        description: AppStrings.featureTrustedPlatformDesc,
                        iconBgColor: AppColors.greenSoft,
                        iconColor: AppColors.green,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isDesktop ? 20.h : 12.h),
                const _StatsBar(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Shared stats bar
class _StatsBar extends StatelessWidget {
  const _StatsBar();

  static const double _desktopBreakpoint = 1024;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= _desktopBreakpoint;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: isDesktop ? 16.h : 18.h,
        horizontal: isDesktop ? 16.w : 40.w,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(isDesktop ? 16.r : 32.r),
        border: Border.all(color: AppColors.panelBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: StatsItem(
              icon: Icons.groups_rounded,
              value: AppStrings.statsLearnersCount,
              label: isDesktop
                  ? AppStrings.statsActiveLearners
                  : AppStrings.statsLearners,
              iconBgColor: AppColors.purpleSoft,
              iconColor: AppColors.accentPurple,
              showDivider: true,
            ),
          ),
          Expanded(
            child: StatsItem(
              icon: Icons.person_outline_rounded,
              value: AppStrings.statsMentorsCount,
              label: isDesktop ? AppStrings.statsExpertMentors : AppStrings.statsMentors,
              iconBgColor: AppColors.goldSoft,
              iconColor: AppColors.gold,
              showDivider: true,
            ),
          ),
          Expanded(
            child: StatsItem(
              icon: Icons.trending_up_rounded,
              value: AppStrings.statsSatisfactionRate,
              label: isDesktop
                  ? AppStrings.statsSatisfactionLabel
                  : AppStrings.statsRateLabel,
              iconBgColor: AppColors.softGreenAlt,
              iconColor: AppColors.green,
            ),
          ),
        ],
      ),
    );
  }
}