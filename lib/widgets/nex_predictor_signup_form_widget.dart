import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nexpredictor/theme/app_colors.dart';
import 'package:nexpredictor/theme/app_strings.dart';
import 'package:nexpredictor/theme/app_screen.dart';
import 'package:nexpredictor/services/mock_auth.dart';

class NexPredictorSignupFormWidget extends StatefulWidget {
  final Function(String name, String email, String password)? onSignup;
  final Function()? onLogin;

  const NexPredictorSignupFormWidget({
    super.key,
    this.onSignup,
    this.onLogin,
  });

  @override
  State<NexPredictorSignupFormWidget> createState() =>
      _NexPredictorSignupFormWidgetState();
}

class _NexPredictorSignupFormWidgetState extends State<NexPredictorSignupFormWidget>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  bool _isLoading = false;
  bool _showPassword = false;
  bool _isLoginLinkHovered = false;
  bool _isSignupHovered = false;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _buttonShineController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();

    _buttonShineController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _buttonShineController.dispose();
    super.dispose();
  }

  void _handleSignup() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() => _isLoading = true);

    _buttonShineController.forward(from: 0);

    final scaffoldMessenger = ScaffoldMessenger.of(context);

    // Try registering via persistent MockAuth
    final success = await MockAuth.register(email, password);

    setState(() => _isLoading = false);

    if (success) {
      // Automatically set session to the registered user
      await MockAuth.setCurrentUser(email);
      await MockAuth.setUserName(email, name);
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text('Account successfully created for $name!'),
          backgroundColor: AppColors.green,
        ),
      );
      if (mounted) {
        widget.onSignup?.call(name, email, password);
      }
    } else {
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('Email is already registered!'),
          backgroundColor: AppColors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = AppScreen.width;
    final isMobile = screenWidth < 480;

    final double computedMaxWidth;
    if (screenWidth >= 1000 && screenWidth <= 1200) {
      computedMaxWidth = 380;
    } else {
      computedMaxWidth = 420;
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
                FocusScope.of(context).unfocus();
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
                    SizedBox(height: isMobile ? 48.sp : 20.sp),

                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Name Field
                          _buildAnimatedFormField(
                            delay: 100,
                            label: "Full Name",
                            placeholder: "John Doe",
                            controller: _nameController,
                            isMobile: isMobile,
                          ),
                          SizedBox(height: isMobile ? 16 : 14.sp),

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
                          SizedBox(height: isMobile ? 24 : 20.sp),
                        ],
                      ),
                    ),

                    // Signup Button
                    _buildSignupButton(isMobile),
                    SizedBox(height: 20.sp),

                    // Redirect to Login Text
                    _buildLoginRedirectText(isMobile),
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
          "Create Account",
          style: TextStyle(
            fontSize: isMobile ? 82.sp : 26,
            fontWeight: FontWeight.w800,
            color: AppColors.navyDark,
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            "Get started with your free account today",
            style: TextStyle(
              fontSize: isMobile ? 48.sp : 12.sp,
              color: AppColors.gray600,
            ),
          ),
        ),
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
                if (obscureText && value.length < 6) {
                  return 'Password must be at least 6 characters';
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

  Widget _buildSignupButton(bool isMobile) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _slideController,
              curve: const Interval(0.5, 1, curve: Curves.fastOutSlowIn),
            ),
          ),
      child: GestureDetector(
        onTap: _isLoading ? null : _handleSignup,
        child: MouseRegion(
          onEnter: (_) {
            setState(() {
              _isSignupHovered = true;
            });
            if (!_isLoading) {
              _buttonShineController.forward(from: 0);
            }
          },
          onExit: (_) {
            setState(() {
              _isSignupHovered = false;
            });
          },
          cursor: _isLoading
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            width: double.infinity,
            transform: Matrix4.translationValues(0.0, _isSignupHovered ? -2.0 : 0.0, 0.0),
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
                  blurRadius: _isSignupHovered ? 28 : 14,
                  offset: _isSignupHovered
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
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "REGISTER",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                  letterSpacing: 1,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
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

  Widget _buildLoginRedirectText(bool isMobile) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _fadeController,
          curve: const Interval(0.6, 1, curve: Curves.easeOut),
        ),
      ),
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              "Already have an account? ",
              style: TextStyle(
                fontSize: 13,
                color: AppColors.gray700,
              ),
            ),
            MouseRegion(
              onEnter: (_) {
                setState(() => _isLoginLinkHovered = true);
              },
              onExit: (_) {
                setState(() => _isLoginLinkHovered = false);
              },
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: widget.onLogin,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  style: TextStyle(
                    fontSize: 13,
                    color: _isLoginLinkHovered
                        ? AppColors.amberDark
                        : AppColors.amber,
                    fontWeight: FontWeight.w700,
                    decoration: _isLoginLinkHovered
                        ? TextDecoration.underline
                        : TextDecoration.none,
                  ),
                  child: const Text("Login"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
