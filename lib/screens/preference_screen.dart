import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/category.dart';
import '../models/exam_type.dart';
import '../models/gender.dart';
import '../models/prediction_session.dart';

import '../services/exam_service.dart';
import '../services/prediction_session_service.dart';
import '../services/mock_auth.dart';
import '../theme/app_colors.dart';
import '../widgets/app_logo_common.dart';

class PreferenceScreen extends StatefulWidget {
  const PreferenceScreen({super.key});

  @override
  State<PreferenceScreen> createState() => _PreferenceScreenState();
}

class _PreferenceScreenState extends State<PreferenceScreen>
    with TickerProviderStateMixin {
  final ExamService _examService = ExamService();
  final PredictionSessionService _sessionService = PredictionSessionService();
  final TextEditingController _rankController = TextEditingController();

  List<ExamType> _examTypes = [];
  ExamType? _selectedExam;
  Category? _selectedCategory;
  Gender? _selectedGender;
  bool _ruralQuota = false;
  bool _localMedium = false;
  bool _isLoading = true;
  bool _isSubmitHovered = false;

  late AnimationController _buttonShineController;
  late AnimationController _formFadeController;

  @override
  void initState() {
    super.initState();
    _loadExamTypes();

    _buttonShineController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _formFadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _rankController.dispose();
    _buttonShineController.dispose();
    _formFadeController.dispose();
    super.dispose();
  }

  Future<void> _loadExamTypes() async {
    try {
      final examTypes = await _examService.getExamTypes();
      setState(() {
        _examTypes = examTypes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load exam types: $e'),
            backgroundColor: AppColors.redAccent,
          ),
        );
      }
    }
  }

  bool get _canSubmit {
    if (_selectedExam == null) {
      return false;
    }

    if (_rankController.text.trim().isEmpty) {
      return false;
    }

    if (_selectedExam!.requiresCategory && _selectedCategory == null) {
      return false;
    }

    if (_selectedExam!.requiresGender && _selectedGender == null) {
      return false;
    }

    return true;
  }

  Future<void> _submit() async {
    final session = PredictionSession(
      examCode: _selectedExam!.code,
      rank: int.parse(_rankController.text),
      category: _selectedCategory?.code,
      gender: _selectedGender,
      rural: _ruralQuota,
      localMedium: _localMedium,
    );

    await _sessionService.saveSession(session);

    if (!mounted) {
      return;
    }

    Navigator.pushNamed(context, '/dashboard');
  }

  void _handleLogout() async {
    await MockAuth.logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.bluePrimary),
              ),
              SizedBox(height: 16),
              Text(
                'Fetching entrance exam profiles...',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.gray600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 1024;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildTopBar(context),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeaderBanner(),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 48.0 : 24.0,
                vertical: 32.0,
              ),
              child: Center(
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 1100 : 680,
                  ),
                  child: _buildFormCard(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildTopBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(70),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(
            bottom: BorderSide(color: AppColors.gray200, width: 1),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const AppLogo(),
                  const SizedBox(width: 12),
                  Container(
                    height: 20,
                    width: 1.5,
                    color: AppColors.gray300,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Preferences',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyDark,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.settings_outlined,
                        color: AppColors.gray600),
                    onPressed: () {},
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _handleLogout,
                    icon: const Icon(Icons.logout_rounded,
                        color: AppColors.redDark, size: 18),
                    label: const Text(
                      'Logout',
                      style: TextStyle(
                        color: AppColors.redDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      backgroundColor: AppColors.redAccent.withOpacity(0.08),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 1024;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.navy,
            AppColors.navySelected,
            AppColors.blueHover,
          ],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 48.0 : 32.0,
        vertical: 36.0,
      ),
      child: Center(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: isDesktop ? 1100 : 680,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.insights_rounded,
                          color: AppColors.amber,
                          size: 26,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Predictor Setup',
                          style: TextStyle(
                            fontSize: isDesktop ? 22 : 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Specify your entrance exam profile below to generate accurate, state-of-the-art college cutoff predictions.',
                      style: TextStyle(
                        fontSize: isDesktop ? 13 : 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.white.withOpacity(0.85),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAcademicCard(ExamType? exam) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.softBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.school_outlined,
                  color: AppColors.bluePrimary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Academic Profile',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navyDark,
                      ),
                    ),
                    Text(
                      'Your target exam and rank information',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.gray500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFE2E8F0)),
          const SizedBox(height: 16),
          _buildExamDropdown(),
          if (exam != null) ...[
            const SizedBox(height: 20),
            _buildRankField(exam),
          ],
        ],
      ),
    );
  }

  Widget _buildReservationCard(ExamType exam) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.softBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.people_alt_outlined,
                  color: AppColors.bluePrimary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Seat & Reservation',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navyDark,
                      ),
                    ),
                    Text(
                      'Configure seat category and quotas',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.gray500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFE2E8F0)),
          const SizedBox(height: 16),
          if (exam.requiresCategory) ...[
            _buildCategoryDropdown(exam),
            const SizedBox(height: 20),
          ],
          if (exam.requiresGender) ...[
            _buildGenderSelector(),
            const SizedBox(height: 20),
          ],
          if (exam.requiresRural || exam.requireLocalMedium) ...[
            _buildQuotasSection(exam),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }

  Widget _buildReservationPlaceholder() {
    return Container(
      height: 330,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFEEF2F6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_turned_in_outlined,
                color: AppColors.gray400,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Reservation Options',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.gray600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Select an entrance exam on the left to configure category, gender, and quota details.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.gray500,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 1024;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: EdgeInsets.all(isDesktop ? 36 : 24),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column: Academic details
                  Expanded(
                    child: _buildAcademicCard(_selectedExam),
                  ),
                  const SizedBox(width: 32),
                  // Right Column: Reservation details or Placeholder
                  Expanded(
                    child: _selectedExam == null
                        ? _buildReservationPlaceholder()
                        : _buildReservationCard(_selectedExam!),
                  ),
                ],
              )
            else
              // Mobile / Tablet vertical stacked layout
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildAcademicCard(_selectedExam),
                  if (_selectedExam != null) ...[
                    const SizedBox(height: 24),
                    _buildReservationCard(_selectedExam!),
                  ],
                ],
              ),
            const SizedBox(height: 32),
            const Divider(color: Color(0xFFE2E8F0)),
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildExamDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Target Entrance Exam',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.navyDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Select the exam for which you want college predictions',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.gray500,
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<ExamType>(
          value: _selectedExam,
          icon: const Icon(Icons.arrow_drop_down_circle_outlined,
              color: AppColors.bluePrimary),
          decoration: InputDecoration(
            fillColor: AppColors.white,
            filled: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.gray300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.gray300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.bluePrimary, width: 2),
            ),
          ),
          hint: const Text(
            'Choose Exam',
            style: TextStyle(color: AppColors.gray500, fontSize: 14),
          ),
          items: _examTypes.map((exam) {
            return DropdownMenuItem(
              value: exam,
              child: Row(
                children: [
                  const Icon(Icons.school_outlined,
                      color: AppColors.bluePrimary, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    exam.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.navyDark,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedExam = value;
              _selectedCategory = null;
              _selectedGender = null;
              _ruralQuota = false;
              _localMedium = false;
              _rankController.clear();
            });
            _formFadeController.forward(from: 0);
          },
        ),
      ],
    );
  }

  Widget _buildRankField(ExamType exam) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          exam.rankLabel,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.navyDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Enter your overall merit rank as printed on the rank card',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.gray500,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _rankController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: InputDecoration(
            hintText: 'Enter Rank (e.g. 15000)',
            hintStyle: const TextStyle(color: AppColors.gray500, fontSize: 14),
            fillColor: AppColors.white,
            filled: true,
            prefixIcon: const Icon(Icons.tag, color: AppColors.bluePrimary),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.gray300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.gray300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.bluePrimary, width: 2),
            ),
          ),
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.navyDark),
          onChanged: (_) {
            setState(() {});
          },
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown(ExamType exam) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Category',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.navyDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Select your reservation seat category claim',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.gray500,
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<Category>(
          value: _selectedCategory,
          icon: const Icon(Icons.arrow_drop_down_circle_outlined,
              color: AppColors.bluePrimary),
          decoration: InputDecoration(
            fillColor: AppColors.white,
            filled: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.gray300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.gray300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.bluePrimary, width: 2),
            ),
          ),
          hint: const Text(
            'Select Category',
            style: TextStyle(color: AppColors.gray500, fontSize: 14),
          ),
          items: exam.categories.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Row(
                children: [
                  const Icon(Icons.people_outline_rounded,
                      color: AppColors.bluePrimary, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    category.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.navyDark,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCategory = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildGenderSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gender',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.navyDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Select gender pool for gender-specific seat allotments',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.gray500,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _GenderCard(
                isSelected: _selectedGender == Gender.male,
                onTap: () {
                  setState(() {
                    _selectedGender = Gender.male;
                  });
                },
                icon: Icons.male_rounded,
                label: 'Male',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _GenderCard(
                isSelected: _selectedGender == Gender.female,
                onTap: () {
                  setState(() {
                    _selectedGender = Gender.female;
                  });
                },
                icon: Icons.female_rounded,
                label: 'Female',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuotasSection(ExamType exam) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reservation & Quotas',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.navyDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Toggle specific quota eligibility if you satisfy requirements',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.gray500,
          ),
        ),
        const SizedBox(height: 12),
        if (exam.requiresRural)
          _buildQuotaTile(
            title: 'Rural Quota',
            description: 'Studied 1st to 10th standard in rural areas',
            icon: Icons.landscape_rounded,
            value: _ruralQuota,
            onChanged: (val) {
              setState(() {
                _ruralQuota = val;
              });
            },
          ),
        if (exam.requireLocalMedium)
          _buildQuotaTile(
            title: 'Kannada Medium',
            description: 'Studied in Kannada medium from 1st to 10th standard',
            icon: Icons.g_translate_rounded,
            value: _localMedium,
            onChanged: (val) {
              setState(() {
                _localMedium = val;
              });
            },
          ),
      ],
    );
  }

  Widget _buildQuotaTile({
    required String title,
    required String description,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gray200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: AppColors.softBlue,
          child: Icon(icon, color: AppColors.bluePrimary, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.navyDark,
          ),
        ),
        subtitle: Text(
          description,
          style: const TextStyle(fontSize: 11, color: AppColors.gray500),
        ),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.bluePrimary,
          activeTrackColor: AppColors.softBlue,
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    final canClick = _canSubmit;

    return MouseRegion(
      onEnter: (_) {
        if (canClick) {
          setState(() => _isSubmitHovered = true);
          _buttonShineController.forward(from: 0);
        }
      },
      onExit: (_) {
        if (canClick) {
          setState(() => _isSubmitHovered = false);
        }
      },
      cursor:
          canClick ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      child: GestureDetector(
        onTap: canClick ? _submit : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          height: 52,
          transform: Matrix4.translationValues(
              0.0, _isSubmitHovered ? -2.0 : 0.0, 0.0),
          decoration: BoxDecoration(
            gradient: canClick
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.blue, AppColors.blueHover],
                  )
                : null,
            color: canClick ? null : AppColors.gray300,
            borderRadius: BorderRadius.circular(12),
            boxShadow: canClick
                ? [
                    BoxShadow(
                      color: AppColors.blueHover.withOpacity(0.25),
                      blurRadius: _isSubmitHovered ? 24 : 12,
                      offset: _isSubmitHovered
                          ? const Offset(0, 8)
                          : const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (canClick)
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'GENERATE PREDICTIONS',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: canClick ? AppColors.white : AppColors.gray500,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: canClick ? AppColors.white : AppColors.gray500,
                      size: 18,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;
  final IconData icon;
  final String label;

  const _GenderCard({
    required this.isSelected,
    required this.onTap,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.softBlue : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.bluePrimary : AppColors.gray300,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.bluePrimary.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                : null,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 28,
                color: isSelected ? AppColors.bluePrimary : AppColors.gray500,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? AppColors.bluePrimary : AppColors.gray700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
