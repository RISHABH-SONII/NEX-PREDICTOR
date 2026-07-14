import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nexpredictor/theme/app_colors.dart';
import 'package:nexpredictor/theme/app_strings.dart';
import 'package:nexpredictor/theme/app_screen.dart';
import 'package:nexpredictor/services/mock_auth.dart';

class NexPredictorLoginFormWidget extends StatefulWidget {
  final Function(String email, String password)? onLogin;
  final Function(String email)? onGoogleLogin;
  final Function()? onRegister;
  final Function()? onForgotPassword;

  const NexPredictorLoginFormWidget({
    super.key,
    this.onLogin,
    this.onGoogleLogin,
    this.onRegister,
    this.onForgotPassword,
  });

  @override
  State<NexPredictorLoginFormWidget> createState() =>
      _NexPredictorLoginFormWidgetState();
}

class _NexPredictorLoginFormWidgetState extends State<NexPredictorLoginFormWidget>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  bool _rememberMe = false;
  bool _isLoading = false;
  bool _showPassword = false;
  bool _isRegisterHovered = false;
  bool _isForgotHovered = false;
  bool _isLoginHovered = false;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _buttonShineController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();

    // Fade animation for form elements
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();

    // Slide up animation
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();

    // Shine effect on button (updated duration to 800ms to match signup button's snappy visual cadence)
    _buttonShineController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _buttonShineController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() => _isLoading = true);

    _buttonShineController.forward(from: 0);

    final scaffoldMessenger = ScaffoldMessenger.of(context);

    // Validate using persistent MockAuth (backed by SharedPreferences)
    final success = await MockAuth.login(email, password);

    setState(() => _isLoading = false);

    if (success) {
      await MockAuth.setCurrentUser(email);
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text('${AppStrings.welcomeLoggedInPrefix}$email'),
          backgroundColor: AppColors.green,
        ),
      );
      if (mounted) {
        widget.onLogin?.call(email, password);
      }
    } else {
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text(AppStrings.invalidEmailOrPassword),
          backgroundColor: AppColors.redAccent,
        ),
      );
    }
  }

  void _showGoogleSignInDialog() async {
    FocusManager.instance.primaryFocus?.unfocus();

    await Future.delayed(const Duration(milliseconds: 250));

    if (!mounted) return;

    const googleAccounts = [
      {'name': 'Rishabh Sharma', 'email': 'rishabh.sharma@gmail.com'},
      {'name': 'Test Faculty', 'email': 'test.faculty@gmail.com'},
    ];
    final email = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return _SocialSignInDialog(
          providerName: 'Google',
          logo: Image.asset('assets/data/images/google.png', width: 32, height: 32),
          accentColor: AppColors.googleBlue,
          accounts: googleAccounts,
        );
      },
    );

    if (email != null && mounted) {
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      setState(() => _isLoading = true);

      // Resolve display name and persist social auth data for signup resumption
      final name = googleAccounts.firstWhere(
        (a) => a['email'] == email,
        orElse: () => {'name': email.split('@').first, 'email': email},
      )['name']!;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('mock_signup_${email.toLowerCase()}_name', name);
      await prefs.setString(
        'mock_signup_${email.toLowerCase()}_authProvider',
        'google',
      );

      await MockAuth.register(email, 'google_login_oauth');
      await MockAuth.setCurrentUser(email);
      setState(() => _isLoading = false);

      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            '${AppStrings.welcomeGoogleLoginPrefix}$email',
          ),
          backgroundColor: AppColors.green,
        ),
      );
      if (mounted) {
        widget.onGoogleLogin?.call(email);
      }
    }
  }

  void _showMicrosoftSignInDialog() async {
    FocusManager.instance.primaryFocus?.unfocus();

    await Future.delayed(const Duration(milliseconds: 250));

    if (!mounted) return;

    const microsoftAccounts = [
      {'name': 'Rishabh NexPredictor', 'email': 'rishabh@nexpredictor.com'},
    ];
    final email = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return _SocialSignInDialog(
          providerName: 'Microsoft',
          logo: const FaIcon(
            FontAwesomeIcons.microsoft,
            color: AppColors.microsoftBlue,
            size: 32,
          ),
          accentColor: AppColors.microsoftBlue,
          accounts: microsoftAccounts,
        );
      },
    );

    if (email != null && mounted) {
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      setState(() => _isLoading = true);

      final name = microsoftAccounts.firstWhere(
        (a) => a['email'] == email,
        orElse: () => {'name': email.split('@').first, 'email': email},
      )['name']!;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('mock_signup_${email.toLowerCase()}_name', name);
      await prefs.setString(
        'mock_signup_${email.toLowerCase()}_authProvider',
        'microsoft',
      );

      await MockAuth.register(email, 'microsoft_login_oauth');
      await MockAuth.setCurrentUser(email);
      setState(() => _isLoading = false);

      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            '${AppStrings.welcomeMicrosoftLoginPrefix}$email',
          ),
          backgroundColor: AppColors.green,
        ),
      );
      if (mounted) {
        widget.onGoogleLogin?.call(email);
      }
    }
  }

  void _showAppleSignInDialog() async {
    FocusManager.instance.primaryFocus?.unfocus();

    await Future.delayed(const Duration(milliseconds: 250));

    if (!mounted) return;

    const appleAccounts = [
      {'name': 'Rishabh AppleID', 'email': 'r.sharma@icloud.com'},
    ];
    final email = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return _SocialSignInDialog(
          providerName: 'Apple',
          logo: const FaIcon(
            FontAwesomeIcons.apple,
            color: AppColors.black,
            size: 32,
          ),
          accentColor: AppColors.black,
          accounts: appleAccounts,
        );
      },
    );

    if (email != null && mounted) {
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      setState(() => _isLoading = true);

      final name = appleAccounts.firstWhere(
        (a) => a['email'] == email,
        orElse: () => {'name': email.split('@').first, 'email': email},
      )['name']!;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('mock_signup_${email.toLowerCase()}_name', name);
      await prefs.setString(
        'mock_signup_${email.toLowerCase()}_authProvider',
        'apple',
      );

      await MockAuth.register(email, 'apple_login_oauth');
      await MockAuth.setCurrentUser(email);
      setState(() => _isLoading = false);

      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            '${AppStrings.welcomeAppleLoginPrefix}$email',
          ),
          backgroundColor: AppColors.green,
        ),
      );
      if (mounted) {
        widget.onGoogleLogin?.call(email);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = AppScreen.width;
    final isMobile = screenWidth < 480;

    final double computedMaxWidth;
    if (screenWidth >= 1000 && screenWidth <= 1200) {
      computedMaxWidth = 380; // Reduced for mid-size screens
    } else {
      computedMaxWidth = 420; // Consistent with signup
    }

    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _slideController,
              curve: Curves.fastOutSlowIn,
            ),
          ),
      child: FadeTransition(
        opacity: _fadeController,
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(
            bottom: isMobile ? View.of(context).viewInsets.bottom / View.of(context).devicePixelRatio : 0,
          ),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(maxWidth: computedMaxWidth),
            decoration: BoxDecoration(
              color: isMobile ? AppColors.surfaceMobile : AppColors.white,
              borderRadius: BorderRadius.circular(isMobile ? 16 : 24),
              boxShadow: isMobile
                  ? null
                  : [
                      BoxShadow(
                        color: AppColors.black.withOpacity(0.05),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
            ),
            child: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus(); // Keyboard dismiss
              },
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 24 : 32.sp,
                  vertical: isMobile ? 26 : 22.sp,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    _buildHeader(isMobile),
                    SizedBox(height: isMobile ? 68.sp : 14.sp),

                    // Social Buttons (Google, Microsoft, Apple)
                    _SocialLoginSection(
                      onGoogleTap: _showGoogleSignInDialog,
                      onMicrosoftTap: _showMicrosoftSignInDialog,
                      onAppleTap: _showAppleSignInDialog,
                    ),
                    SizedBox(height: isMobile ? 16 : 18.sp),

                    // Divider
                    _buildDivider(),
                    SizedBox(height: isMobile ? 16 : 18.sp),

                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Email Field
                          _buildAnimatedFormField(
                            delay: 200,
                            label: AppStrings.emailUsernameLabel,
                            placeholder: AppStrings.emailPlaceholder,
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            isMobile: isMobile,
                          ),
                          SizedBox(height: isMobile ? 16 : 14.sp),

                          // Password Field
                          _buildAnimatedFormField(
                            delay: 300,
                            label: AppStrings.passwordLabel,
                            placeholder: AppStrings.passwordPlaceholder,
                            controller: _passwordController,
                            obscureText: !_showPassword,
                            isMobile: isMobile,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _showPassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: AppColors.gray500,
                              ),
                              onPressed: () {
                                setState(() => _showPassword = !_showPassword);
                              },
                            ),
                          ),
                          SizedBox(height: isMobile ? 16 : 14.sp),
                        ],
                      ),
                    ),

                    _buildFormFooter(isMobile, screenWidth),
                    SizedBox(height: 10.sp),

                    // Login Button
                    _buildLoginButton(isMobile),
                    if (screenWidth > 1100) ...[
                      SizedBox(height: 8.sp),
                      Align(
                        alignment: Alignment.centerRight,
                        child: _buildForgotPasswordLink(isMobile),
                      ),
                    ],
                    SizedBox(height: 16.sp),

                    // Signup Text
                    _buildSignupText(isMobile),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          AppStrings.welcomeBackGreeting,
          style: TextStyle(
            fontSize: isMobile ? 82.sp : 26,
            fontWeight: FontWeight.w800,
            color: AppColors.navyDark,
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            AppStrings.signInSubtitle,
            style: TextStyle(
              fontSize: isMobile ? 48.sp : 12.sp,
              color: AppColors.gray600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: AppColors.gray300)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            AppStrings.orLoginWithCredentials,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.gray400,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(child: Container(height: 1, color: AppColors.gray300)),
      ],
    );
  }

  Widget _buildAnimatedFormField({
    required int delay,
    required String label,
    required String placeholder,
    required TextEditingController controller,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    required bool isMobile,
    Widget? suffixIcon,
  }) {
    return SlideTransition(
      position: Tween<Offset>(begin: Offset(0, 0.02 * delay), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _slideController,
              curve: Interval(
                delay / 1000,
                (delay + 600) / 1000,
                curve: Curves.fastOutSlowIn,
              ),
            ),
          ),
      child: FadeTransition(
        opacity: Tween<double>(begin: 0, end: 1).animate(
          CurvedAnimation(
            parent: _fadeController,
            curve: Interval(delay / 600, 1, curve: Curves.easeOut),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.black87,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              textInputAction: TextInputAction.next,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '$label${AppStrings.isRequiredSuffix}';
                }
                if (keyboardType == TextInputType.emailAddress &&
                    !RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                    ).hasMatch(value.trim())) {
                  return AppStrings.enterValidEmail;
                }

                return null;
              },
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle: const TextStyle(fontSize: 14, color: AppColors.gray500),
                fillColor: AppColors.gray100,
                filled: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: isMobile ? 10 : 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.gray300),
                ),

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.gray300),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.amber,
                    width: 1,
                  ),
                ),

                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.red, width: 1),
                ),

                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.red, width: 1.2),
                ),
                suffixIcon: suffixIcon,
              ),
              style: const TextStyle(fontSize: 14, fontFamily: 'DM Sans'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForgotPasswordLink(bool isMobile) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => _isForgotHovered = true);
      },
      onExit: (_) {
        setState(() => _isForgotHovered = false);
      },
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onForgotPassword,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          style: TextStyle(
            fontSize: 10,
            color: _isForgotHovered
                ? AppColors.blueDeep
                : AppColors.bluePrimary,
            fontWeight: FontWeight.w700,
            decoration: _isForgotHovered
                ? TextDecoration.underline
                : TextDecoration.none,
          ),
          child: const Text(AppStrings.forgotPassword),
        ),
      ),
    );
  }

  Widget _buildFormFooter(bool isMobile, double screenWidth) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Checkbox(
              value: _rememberMe,
              onChanged: (value) {
                setState(() => _rememberMe = value ?? false);
              },
              checkColor: AppColors.white,
              activeColor: AppColors.amber,
            ),
            Text(
              AppStrings.keepMeLoggedIn,
              style: TextStyle(
                fontSize: isMobile ? 12 : 13,
                color: AppColors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        if (screenWidth <= 1100) _buildForgotPasswordLink(isMobile),
      ],
    );
  }

  Widget _buildLoginButton(bool isMobile) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _slideController,
              curve: const Interval(0.5, 1, curve: Curves.fastOutSlowIn),
            ),
          ),
      child: GestureDetector(
        onTap: _isLoading ? null : _handleLogin,
        child: MouseRegion(
          onEnter: (_) {
            setState(() {
              _isLoginHovered = true;
            });
            if (!_isLoading) {
              _buttonShineController.forward(from: 0);
            }
          },
          onExit: (_) {
            setState(() {
              _isLoginHovered = false;
            });
          },
          cursor: _isLoading
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            width: double.infinity,
            transform: Matrix4.translationValues(0.0, _isLoginHovered ? -2.0 : 0.0, 0.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.blue, AppColors.blueHover],
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppColors.blueHover.withOpacity(0.25),
                  blurRadius: _isLoginHovered ? 28 : 14,
                  offset: _isLoginHovered
                      ? const Offset(0, 10)
                      : const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Shine effect - covers full height and is clipped by ClipRRect
                  AnimatedBuilder(
                    animation: _buttonShineController,
                    builder: (context, child) {
                      final curvedValue = CurvedAnimation(
                        parent: _buttonShineController,
                        curve: Curves.easeInOutCubic,
                      ).value;
                      return Positioned(
                        left: curvedValue * 600 - 200,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: 150,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.transparent,
                                AppColors.white.withOpacity(0.25),
                                AppColors.transparent,
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  // Button content with padding determines stack size
                  Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: isMobile ? 12 : 14,
                      horizontal: 24,
                    ),
                    child: _isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.white.withOpacity(0.8),
                              ),
                              strokeWidth: 2,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppStrings.btnLogin,
                                style: TextStyle(
                                  fontSize: isMobile ? 14 : 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                '→',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSignupText(bool isMobile) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _fadeController,
          curve: const Interval(0.6, 1, curve: Curves.easeOut),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            AppStrings.dontHaveAccountPrefix,
            style: TextStyle(
              fontSize: isMobile ? 12 : 13,
              color: AppColors.gray700,
            ),
          ),
          MouseRegion(
            onEnter: (_) {
              setState(() => _isRegisterHovered = true);
            },
            onExit: (_) {
              setState(() => _isRegisterHovered = false);
            },
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: widget.onRegister,
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  fontSize: 13,
                  color: _isRegisterHovered
                      ? AppColors.amberDark
                      : AppColors.amber,
                  fontWeight: FontWeight.w700,
                  decoration: _isRegisterHovered
                      ? TextDecoration.underline
                      : TextDecoration.none,
                ),
                child: const Text(AppStrings.register),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialLoginSection extends StatelessWidget {
  final VoidCallback onGoogleTap;
  final VoidCallback onMicrosoftTap;
  final VoidCallback onAppleTap;

  const _SocialLoginSection({
    required this.onGoogleTap,
    required this.onMicrosoftTap,
    required this.onAppleTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SocialButton(
          icon: Image.asset('assets/data/images/google.png', width: 18, height: 18),
          text: AppStrings.continueWithGoogle,
          onTap: onGoogleTap,
        ),

        const SizedBox(height: 10),

        _SocialButton(
          icon: const FaIcon(
            FontAwesomeIcons.microsoft,
            color: AppColors.microsoftBlue,
            size: 18,
          ),
          text: AppStrings.continueWithMicrosoft,
          onTap: onMicrosoftTap,
        ),

        const SizedBox(height: 10),

        _SocialButton(
          icon: const FaIcon(
            FontAwesomeIcons.apple,
            color: AppColors.black,
            size: 18,
          ),
          text: AppStrings.continueWithApple,
          onTap: onAppleTap,
        ),
      ],
    );
  }
}

class _SocialButton extends StatefulWidget {
  final Widget icon;
  final String text;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  State<_SocialButton> createState() => _SocialButtonState();
}

class _SocialButtonState extends State<_SocialButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) {
          setState(() => _isPressed = true);
        },
        onTapUp: (_) {
          setState(() => _isPressed = false);
        },
        onTapCancel: () {
          setState(() => _isPressed = false);
        },
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isPressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            width: double.infinity,
            height: 42,
            transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isHovered
                    ? AppColors.amber
                    : AppColors.gray200,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withOpacity(0.03),
                  blurRadius: _isPressed ? 2 : (_isHovered ? 10 : 4),
                  offset: Offset(0, _isPressed ? 1 : (_isHovered ? 4 : 2)),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  SizedBox(width: 24, child: Center(child: widget.icon)),

                  Expanded(
                    child: Center(
                      child: Text(
                        widget.text,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialSignInDialog extends StatefulWidget {
  final String providerName;
  final Widget logo;
  final List<Map<String, String>> accounts;
  final Color accentColor;

  const _SocialSignInDialog({
    required this.providerName,
    required this.logo,
    required this.accounts,
    required this.accentColor,
  });

  @override
  State<_SocialSignInDialog> createState() => _SocialSignInDialogState();
}

class _SocialSignInDialogState extends State<_SocialSignInDialog> {
  String? _loadingEmail;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: AppColors.white,
      elevation: 24,
      child: Container(
        width: 380,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(20),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.close, color: AppColors.gray500, size: 20),
                  ),
                ),
              ),

              widget.logo,
              const SizedBox(height: 16),

              Text(
                '${AppStrings.signInWithPrefix}${widget.providerName}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.googleText,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                AppStrings.toContinueToNexScholars,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.gray600),
              ),

              const SizedBox(height: 20),

              ...List.generate(widget.accounts.length, (index) {
                final acc = widget.accounts[index];
                final email = acc['email']!;
                final name = acc['name']!;
                final isThisLoading = _loadingEmail == email;

                return Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: isThisLoading
                          ? const SizedBox(
                              width: 40,
                              height: 40,
                              child: Padding(
                                padding: EdgeInsets.all(8),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              ),
                            )
                          : CircleAvatar(
                              backgroundColor: widget.accentColor.withOpacity(0.1),
                              child: Text(
                                name[0],
                                style: TextStyle(
                                  color: widget.accentColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                      title: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(email),
                      trailing: isThisLoading
                          ? null
                          : const Icon(Icons.keyboard_arrow_right),
                      onTap: _loadingEmail != null
                          ? null
                          : () async {
                              setState(() {
                                _loadingEmail = email;
                              });
                              final navigator = Navigator.of(context);
                              await Future.delayed(
                                const Duration(milliseconds: 900),
                              );

                              if (mounted) {
                                navigator.pop(email);
                              }
                            },
                    ),
                    const Divider(color: AppColors.gray200),
                  ],
                );
              }),

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.gray100,
                  child: Icon(
                    Icons.person_add_alt_1_outlined,
                    color: AppColors.gray700,
                  ),
                ),
                title: const Text(
                  'Use another account',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.blueLink,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context, 'new_user@gmail.com');
                },
              ),

              const SizedBox(height: 20),

              Text(
                '${AppStrings.socialDisclaimerPrefix}${widget.providerName}${AppStrings.socialDisclaimerSuffix}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.gray500,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
