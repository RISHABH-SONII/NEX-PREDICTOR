import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nexpredictor/theme/app_colors.dart';
import 'package:nexpredictor/theme/app_strings.dart';
import 'package:nexpredictor/widgets/app_logo_common.dart';
import 'package:nexpredictor/widgets/background_image_wrapper.dart';
import 'package:nexpredictor/widgets/feature_item.dart';
import 'package:nexpredictor/widgets/nex_predictor_login_form_widget.dart';
import 'package:nexpredictor/widgets/stats_item.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Called after a successful login or social-auth simulation
  Future<void> _handlePostAuth(String email) async {
    // Ensure the widget is still in the tree before navigating
    if (!mounted) return;

    // Navigate to the startup-router in NexPredictor
    Navigator.of(context).pushReplacementNamed('/startup-router');
  }

  void _switchToSignup() {
    Navigator.of(context).pushNamed('/signup');
  }

  void _handleForgotPassword() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password reset link is disabled. Please contact admin support.'),
        backgroundColor: AppColors.blueAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: _AuthResponsiveLayout(
        onPostAuth: _handlePostAuth,
        onSwitchToSignup: _switchToSignup,
        onForgotPassword: _handleForgotPassword,
      ),
    );
  }
}

// Responsive layout — shared shell for desktop/mobile
class _AuthResponsiveLayout extends StatefulWidget {
  final Future<void> Function(String email) onPostAuth;
  final VoidCallback onSwitchToSignup;
  final VoidCallback onForgotPassword;

  const _AuthResponsiveLayout({
    required this.onPostAuth,
    required this.onSwitchToSignup,
    required this.onForgotPassword,
  });

  @override
  State<_AuthResponsiveLayout> createState() => _AuthResponsiveLayoutState();
}

class _AuthResponsiveLayoutState extends State<_AuthResponsiveLayout> {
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
                  return _MobileDrawerBody(
                    onPostAuth: (email) async {
                      Navigator.of(ctx).pop(); // Close drawer
                      await widget.onPostAuth(email);
                    },
                    onSwitchToSignup: widget.onSwitchToSignup,
                    onForgotPassword: widget.onForgotPassword,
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
                    child: const _LoginHeroContent(),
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
                      child: NexPredictorLoginFormWidget(
                        onLogin: (email, password) => widget.onPostAuth(email),
                        onGoogleLogin: (email) => widget.onPostAuth(email),
                        onRegister: widget.onSwitchToSignup,
                        onForgotPassword: widget.onForgotPassword,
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
                      child: const _LoginHeroContent(),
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
class _MobileDrawerBody extends StatelessWidget {
  final Future<void> Function(String email) onPostAuth;
  final VoidCallback onSwitchToSignup;
  final VoidCallback onForgotPassword;

  const _MobileDrawerBody({
    required this.onPostAuth,
    required this.onSwitchToSignup,
    required this.onForgotPassword,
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

                NexPredictorLoginFormWidget(
                  onLogin: (email, password) => onPostAuth(email),
                  onGoogleLogin: (email) => onPostAuth(email),
                  onRegister: onSwitchToSignup,
                  onForgotPassword: onForgotPassword,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// HERO CONTENT — Login variant
class _LoginHeroContent extends StatelessWidget {
  const _LoginHeroContent();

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
        constraints: BoxConstraints(minHeight: isDesktop ? MediaQuery.of(context).size.height - 80.h : 0),
        child: Column(
          mainAxisAlignment:
              isDesktop ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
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
                      TextSpan(text: AppStrings.empoweringTheNext),
                      TextSpan(
                        text: AppStrings.generation,
                        style: TextStyle(color: AppColors.gold),
                      ),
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
                    AppStrings.loginHeroSubtitle,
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
              label:
                  isDesktop ? AppStrings.statsActiveLearners : AppStrings.statsLearners,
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
