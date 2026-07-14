import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexpredictor/models/college.dart';
import 'package:nexpredictor/models/exam_type.dart';
import 'package:nexpredictor/services/collage_service.dart';
import 'package:nexpredictor/services/exam_service.dart';
import 'package:nexpredictor/services/exam_config_service.dart';
import 'package:nexpredictor/services/filter_service.dart';
import 'package:nexpredictor/services/staticis_service.dart';
import 'package:nexpredictor/services/college_filter_service.dart';
import 'package:nexpredictor/widgets/filter_widgets.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/prediction_session.dart';
import '../services/prediction_session_service.dart';
import '../services/mock_auth.dart';
import '../widgets/app_logo_common.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PredictionSessionService _sessionService = PredictionSessionService();
  final ExamService _examService = ExamService();
  final CollegeService _collegeService = CollegeService();

  final CollegeTypeFilterService _collegeTypeFilterService = CollegeTypeFilterService();
  final CourseDurationFilterService _courseDurationFilterService = CourseDurationFilterService();
  final DegreeFilterService _degreeFilterService = DegreeFilterService();
  final BranchFilterService _branchFilterService = BranchFilterService();
  final StateFilterService _stateFilterService = StateFilterService();
  final PlacementFilterService _placementFilterService = PlacementFilterService();
  final PackageFilterService _packageFilterService = PackageFilterService();
  final SearchFilterService _searchFilterService = SearchFilterService();

  final TextEditingController _searchController = TextEditingController();

  PredictionSession? _session;
  List<ExamType> _examTypes = [];
  bool _loading = true;
  List<College> _allColleges = [];
  ExamConfig? _examConfig;

  bool _showFilters = true;
  String _sortBy = 'Closing Rank (Low to High)';
  String _activeTab = 'Predicted Colleges';

  final Set<String> _expandedColleges = {'National Institute of Technology, Tiruchirappalli'};

  final List<College> _shortlistedColleges = [];
  final List<College> _compareColleges = [];
  List<College> _orderedColleges = [];
  String _studentName = 'Student';

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSession() async {
    await _sessionService.loadFromCache();
    if (_sessionService.session == null) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/preferences');
      }
      return;
    }

    _session = _sessionService.session;
    try {
      _examTypes = await _examService.getExamTypes();
      await ExamConfigService.loadConfigs();
    } catch (e) {
      debugPrint('Error loading config data: $e');
    }
    _allColleges = await _collegeService.getAllColleges();
    _examConfig = ExamConfigService.getConfig(_session!.examCode);

    final currentUserEmail = await MockAuth.getCurrentUser();
    if (currentUserEmail != null) {
      _studentName = await MockAuth.getUserName(currentUserEmail);
    }

    final examCode = _session!.examCode;
    final defaults = _examConfig?.defaultFilters;
    if (defaults != null) {
      _collegeTypeFilterService.set(examCode, defaults.collegeTypes.toSet());
      _courseDurationFilterService.set(examCode, defaults.durations.toSet());
      _degreeFilterService.set(examCode, defaults.degrees.toSet());
      _branchFilterService.set(examCode, defaults.branches.toSet());
      _stateFilterService.set(examCode, defaults.states.toSet());
    } else {
      _collegeTypeFilterService.set(examCode, {});
      _courseDurationFilterService.set(examCode, {});
      _degreeFilterService.set(examCode, {});
      _branchFilterService.set(examCode, {});
      _stateFilterService.set(examCode, {});
    }

    _placementFilterService.set(examCode, const RangeValues(40.0, 90.0));
    _packageFilterService.set(examCode, const RangeValues(5.0, 30.0));
    _searchFilterService.set(examCode, '');
    _searchController.text = '';

    setState(() {
      _loading = false;
    });
  }

  String _getExamTitle(String examCode) {
    if (_examTypes.isEmpty) return '$examCode 2026 College Predictor';

    try {
      final exam = _examTypes.firstWhere((e) => e.code == examCode);
      final suffix = ExamConfigService.getConfig(examCode).titleSuffix;
      return '${exam.name} 2026 College Predictor$suffix';
    } catch (_) {
      return '$examCode 2026 College Predictor';
    }
  }



  List<College> get _filteredColleges {
    if (_session == null || _examConfig == null) return [];

    final examCode = _session!.examCode;

    return CollegeFilterService.filterColleges(
      examType: examCode,
      allColleges: _allColleges,
      searchQuery: _searchFilterService.get(examCode),
      selectedCollegeTypes: _collegeTypeFilterService.get(examCode),
      selectedBranches: _branchFilterService.get(examCode),
      selectedStates: _stateFilterService.get(examCode),
      selectedDurations: _courseDurationFilterService.get(examCode),
      selectedDegrees: _degreeFilterService.get(examCode),
      packageRange: _packageFilterService.get(examCode),
      placementRange: _placementFilterService.get(examCode),
      sortBy: _sortBy,
      hasPlacementStats: _examConfig!.hasPlacementStats,
    );
  }

  void _clearAllFilters() {
    if (_session == null) return;
    final examCode = _session!.examCode;
    setState(() {
      _collegeTypeFilterService.clear(examCode);
      _courseDurationFilterService.clear(examCode);
      _degreeFilterService.clear(examCode);
      _branchFilterService.clear(examCode);
      _stateFilterService.clear(examCode);
      _placementFilterService.clear(examCode);
      _packageFilterService.clear(examCode);
      _searchFilterService.clear(examCode);
      _searchController.clear();
    });
  }

  int get _appliedFiltersCount {
    if (_session == null) return 0;
    final examCode = _session!.examCode;
    int count = 0;
    if (_collegeTypeFilterService.get(examCode).isNotEmpty) count++;
    if (_courseDurationFilterService.get(examCode).isNotEmpty) count++;
    if (_degreeFilterService.get(examCode).isNotEmpty) count++;
    if (_branchFilterService.get(examCode).isNotEmpty) count++;
    if (_stateFilterService.get(examCode).isNotEmpty) count++;
    if (_placementFilterService.get(examCode).start > 40.0 || _placementFilterService.get(examCode).end < 90.0) count++;
    if (_packageFilterService.get(examCode).start > 5.0 || _packageFilterService.get(examCode).end < 30.0) count++;
    if (_searchFilterService.get(examCode).isNotEmpty) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _session == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
          ),
        ),
      );
    }

    final session = _session!;

    return Theme(
      data: ThemeData.light().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          primary: const Color(0xFF2563EB),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F8FA),
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _buildTopHeader(context),

              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildUserCriteriaBanner(context, session),
                        const SizedBox(height: 16),

                        _buildNavigationTabs(context),
                        const SizedBox(height: 16),

                        if (_activeTab == 'Predicted Colleges') ...[
                          _buildControlPanelHeader(context),
                          const SizedBox(height: 12),

                          if (_showFilters) ...[
                            _buildFilterPanel(context),
                            const SizedBox(height: 16),
                          ],

                          _buildQuickChipsRow(context),
                          const SizedBox(height: 16),

                          _buildResultsOverview(context),
                          const SizedBox(height: 12),

                          _buildResultsList(context, session),
                          const SizedBox(height: 20),

                          _buildFooterPagination(context),
                        ] else if (_activeTab == 'Shortlisted') ...[
                          _buildShortlistedTab(context),
                        ] else if (_activeTab == 'Order Colleges') ...[
                          _buildOrderCollegesTab(context),
                        ],
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const AppLogo(),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Color(0xFF64748B)),
                onPressed: () {},
                tooltip: 'Settings',
              ),
              IconButton(
                icon: const Icon(Icons.logout_outlined, color: Color(0xFF64748B)),
                onPressed: () async {
                  await _sessionService.clearSession();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, '/');
                  }
                },
                tooltip: 'Logout',
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildUserCriteriaBanner(BuildContext context, PredictionSession session) {
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 768;

    final String title = _getExamTitle(session.examCode);
    final String rank = session.rank.toString();
    final String category = _examService.getCategoryName(
      examType: session.examCode,
      categoryCode: session.category,
      examTypes: _examTypes,
    );
    final String domicileState = _examService.getDomicileState(session.examCode);
    final String gender = _examService.getGenderName(session.gender);

    final badges = [
      _buildCriteriaBadge('Rank', rank, Icons.bar_chart_outlined),
      _buildCriteriaBadge('Category', category, Icons.person_outline),
      _buildCriteriaBadge('Domicile', domicileState, Icons.location_on_outlined),
      _buildCriteriaBadge('Gender', gender, Icons.face_outlined),
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB), Color(0xFF4F46E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70, width: 1.2),
                        backgroundColor: Colors.white.withOpacity(0.08),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 14),
                      label: const Text('Edit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/preferences');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: badges,
                ),
              ],
            )
          : Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: badges,
                  ),
                ),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70, width: 1.2),
                    backgroundColor: Colors.white.withOpacity(0.08),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/preferences');
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildCriteriaBadge(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationTabs(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 768;

    final tabs = ['Predicted Colleges', 'Shortlisted', 'Order Colleges'];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        mainAxisAlignment: isMobile ? MainAxisAlignment.spaceAround : MainAxisAlignment.start,
        children: tabs.map((tab) {
          final active = tab == _activeTab;
          return InkWell(
            onTap: () {
              setState(() {
                _activeTab = tab;
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24, vertical: 14),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: active ? const Color(0xFF2563EB) : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
              child: Text(
                tab,
                style: TextStyle(
                  color: active ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                  fontWeight: active ? FontWeight.bold : FontWeight.w600,
                  fontSize: isMobile ? 12 : 14,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildControlPanelHeader(BuildContext context) {
    if (_session == null) return const SizedBox();
    final examCode = _session!.examCode;
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 768;

    final filterButton = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF2563EB),
        side: const BorderSide(color: Color(0xFFBFDBFE)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      icon: Icon(_showFilters ? Icons.expand_less : Icons.expand_more, size: 16),
      label: Text(_showFilters ? 'Hide Filters' : 'Show Filters', style: const TextStyle(fontWeight: FontWeight.bold)),
      onPressed: () {
        setState(() {
          _showFilters = !_showFilters;
        });
      },
    );

    final appliedBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F4EA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '✓ $_appliedFiltersCount Filters Applied',
        style: const TextStyle(
          color: Color(0xFF137333),
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );

    final searchField = SizedBox(
      width: isMobile ? double.infinity : 280,
      height: 40,
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() {
            _searchFilterService.set(examCode, val);
          });
        },
        decoration: InputDecoration(
          hintText: 'Search college or branch',
          prefixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF94A3B8)),
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
      ),
    );

    final legend = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Probability',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 4),
        const Icon(Icons.info_outline, size: 14, color: Color(0xFF94A3B8)),
        const SizedBox(width: 12),
        _legendTag('High', const Color(0xFF3FB950), const Color(0xFFE6F4EA)),
        const SizedBox(width: 6),
        _legendTag('Medium', const Color(0xFFD29922), const Color(0xFFFFF3E0)),
        const SizedBox(width: 6),
        _legendTag('Low', const Color(0xFFF85149), const Color(0xFFFFEBEE)),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: filterButton),
              const SizedBox(width: 8),
              appliedBadge,
            ],
          ),
          const SizedBox(height: 12),
          searchField,
          const SizedBox(height: 12),
          Center(child: legend),
        ],
      );
    }

    return Row(
      children: [
        filterButton,
        const SizedBox(width: 12),
        appliedBadge,
        const SizedBox(width: 16),
        Expanded(child: searchField),
        const SizedBox(width: 16),
        legend,
      ],
    );
  }

  Widget _legendTag(String text, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: textColor.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildFilterPanel(BuildContext context) {
    if (_session == null || _examConfig == null) return const SizedBox();
    final examCode = _session!.examCode;
    final config = _examConfig!;
    final double width = MediaQuery.of(context).size.width;
    final bool isDesktop = width >= 1000;
    final bool isTablet = width >= 600 && width < 1000;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: CollegeTypeFilterWidget(examType: examCode, service: _collegeTypeFilterService, options: config.collegeTypes, onChanged: () => setState(() {}))),
                    _verticalDivider(),
                    Expanded(child: CourseDurationFilterWidget(examType: examCode, service: _courseDurationFilterService, options: config.durations, onChanged: () => setState(() {}))),
                    _verticalDivider(),
                    Expanded(child: DegreeFilterWidget(examType: examCode, service: _degreeFilterService, options: config.degrees, onChanged: () => setState(() {}))),
                    _verticalDivider(),
                    Expanded(child: BranchFilterWidget(examType: examCode, service: _branchFilterService, options: config.branches, onChanged: () => setState(() {}))),
                    _verticalDivider(),
                    Expanded(child: StateFilterWidget(examType: examCode, service: _stateFilterService, options: config.states, onChanged: () => setState(() {}))),
                  ],
                )
              : isTablet
                  ? Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: CollegeTypeFilterWidget(examType: examCode, service: _collegeTypeFilterService, options: config.collegeTypes, onChanged: () => setState(() {}))),
                            _verticalDivider(),
                            Expanded(child: CourseDurationFilterWidget(examType: examCode, service: _courseDurationFilterService, options: config.durations, onChanged: () => setState(() {}))),
                          ],
                        ),
                        const Divider(height: 32, color: Color(0xFFE2E8F0)),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: DegreeFilterWidget(examType: examCode, service: _degreeFilterService, options: config.degrees, onChanged: () => setState(() {}))),
                            _verticalDivider(),
                            Expanded(child: BranchFilterWidget(examType: examCode, service: _branchFilterService, options: config.branches, onChanged: () => setState(() {}))),
                          ],
                        ),
                        const Divider(height: 32, color: Color(0xFFE2E8F0)),
                        StateFilterWidget(examType: examCode, service: _stateFilterService, options: config.states, onChanged: () => setState(() {})),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CollegeTypeFilterWidget(examType: examCode, service: _collegeTypeFilterService, options: config.collegeTypes, onChanged: () => setState(() {}), isMobile: true),
                        CourseDurationFilterWidget(examType: examCode, service: _courseDurationFilterService, options: config.durations, onChanged: () => setState(() {}), isMobile: true),
                        DegreeFilterWidget(examType: examCode, service: _degreeFilterService, options: config.degrees, onChanged: () => setState(() {}), isMobile: true),
                        BranchFilterWidget(examType: examCode, service: _branchFilterService, options: config.branches, onChanged: () => setState(() {}), isMobile: true),
                        StateFilterWidget(examType: examCode, service: _stateFilterService, options: config.states, onChanged: () => setState(() {}), isMobile: true),
                      ],
                    ),

          if (config.hasPlacementStats) ...[
            const Divider(height: 32, color: Color(0xFFE2E8F0)),

            width >= 800
                ? Row(
                    children: [
                      Expanded(child: PlacementFilterWidget(examType: examCode, service: _placementFilterService, onChanged: () => setState(() {}))),
                      const SizedBox(width: 40),
                      Expanded(child: PackageFilterWidget(examType: examCode, service: _packageFilterService, onChanged: () => setState(() {}))),
                    ],
                  )
                : Column(
                    children: [
                      PlacementFilterWidget(examType: examCode, service: _placementFilterService, onChanged: () => setState(() {})),
                      const SizedBox(height: 16),
                      PackageFilterWidget(examType: examCode, service: _packageFilterService, onChanged: () => setState(() {})),
                    ],
                  ),
          ],

          const Divider(height: 32, color: Color(0xFFE2E8F0)),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF64748B),
                ),
                onPressed: _clearAllFilters,
                child: const Row(
                  children: [
                    Icon(Icons.refresh, size: 16),
                    SizedBox(width: 6),
                    Text('Clear All', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                onPressed: () {
                  setState(() {});
                },
                child: const Text('Apply Filters', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 150,
      color: const Color(0xFFE2E8F0),
      margin: const EdgeInsets.symmetric(horizontal: 16),
    );
  }

  Widget _buildQuickChipsRow(BuildContext context) {
    if (_session == null || _examConfig == null) return const SizedBox();
    final examCode = _session!.examCode;
    final config = _examConfig!;

    final chips = config.examType == 'NEET'
        ? ['Government Medical', 'Private Medical', 'Dental', 'All India Quota']
        : ['Top 5 NITs', 'Top 10 NITs', 'CS & IT Branches', 'Core Branches', 'Near My State'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...chips.map((chip) {
            final active = _stateFilterService.get(examCode).contains(chip) ||
                _collegeTypeFilterService.get(examCode).contains(chip) ||
                (chip == 'CS & IT Branches' &&
                    _branchFilterService.get(examCode).any((b) => b.contains('Computer Science') || b.contains('CS & IT')));

            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: FilterChip(
                label: Text(chip),
                selected: active,
                onSelected: (bool selected) {
                  setState(() {
                    if (chip == 'CS & IT Branches') {
                      final branches = _branchFilterService.get(examCode);
                      if (selected) {
                        branches.add('Computer Science & Allied Branches');
                      } else {
                        branches.remove('Computer Science & Allied Branches');
                      }
                      _branchFilterService.set(examCode, branches);
                    } else if (chip == 'Near My State') {
                      final states = _stateFilterService.get(examCode);
                      if (selected) {
                        states.add('Near My State');
                      } else {
                        states.remove('Near My State');
                      }
                      _stateFilterService.set(examCode, states);
                    } else if (config.collegeTypes.contains(chip)) {
                      final types = _collegeTypeFilterService.get(examCode);
                      if (selected) {
                        types.add(chip);
                      } else {
                        types.remove(chip);
                      }
                      _collegeTypeFilterService.set(examCode, types);
                    } else if (config.states.contains(chip)) {
                      final states = _stateFilterService.get(examCode);
                      if (selected) {
                        states.add(chip);
                      } else {
                        states.remove(chip);
                      }
                      _stateFilterService.set(examCode, states);
                    }
                  });
                },
                backgroundColor: Colors.white,
                selectedColor: const Color(0xFFEFF6FF),
                checkmarkColor: const Color(0xFF2563EB),
                labelStyle: TextStyle(
                  color: active ? const Color(0xFF2563EB) : const Color(0xFF475569),
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: active ? const Color(0xFFBFDBFE) : const Color(0xFFE2E8F0)),
                ),
              ),
            );
          }),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFE2E8F0)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            icon: const Icon(Icons.keyboard_arrow_down, size: 14, color: Color(0xFF64748B)),
            label: const Text('More', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
            onPressed: () {},
          )
        ],
      ),
    );
  }

  Widget _buildResultsOverview(BuildContext context) {
    final colleges = _filteredColleges;
    final count = colleges.length;
    final collegeCount = colleges.map((c) => c.name).toSet().length;
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 500;

    final sortDropdown = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButton<String>(
        value: _sortBy,
        underline: const SizedBox(),
        isExpanded: false,
        style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12, fontWeight: FontWeight.bold),
        items: [
          'Closing Rank (Low to High)',
          'Closing Rank (High to Low)',
          if (_examConfig?.hasPlacementStats == true) 'Average Package (High to Low)',
        ].map((s) {
          return DropdownMenuItem<String>(
            value: s,
            child: Text(s, overflow: TextOverflow.ellipsis),
          );
        }).toList(),
        onChanged: (val) {
          if (val != null) {
            setState(() {
              _sortBy = val;
            });
          }
        },
      ),
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count branches across $collegeCount colleges',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text('Sort by', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
              const SizedBox(width: 8),
              Expanded(child: sortDropdown),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            '$count branches across $collegeCount colleges',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF0F172A)),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        const Text('Sort by', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
        const SizedBox(width: 8),
        sortDropdown,
      ],
    );
  }

  Widget _buildResultsList(BuildContext context, PredictionSession session) {
    final colleges = _filteredColleges;
    if (colleges.isEmpty) {
      return const Card(
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(40.0),
          child: Center(
            child: Text(
              'No colleges found matching your filter criteria.',
              style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500),
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: colleges.length,
      separatorBuilder: (ctx, i) => const SizedBox(height: 12),
      itemBuilder: (ctx, i) {
        final item = colleges[i];
        final isExpanded = _expandedColleges.contains(item.name);
        return _buildCollegeCard(item, isExpanded, session.rank);
      },
    );
  }

  Widget _buildCollegeCard(
    College item,
    bool isExpanded,
    int userRank, {
    Widget? leadingOverride,
    List<Widget>? trailingActions,
    bool showExpandCollapse = true,
    bool isCompact = false,
    bool isReorderable = false,
  }) {
    if (_session == null) return const SizedBox();
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = isCompact || (width < 768);

    final calculatedProb = StaticisService.getProbability(_session!.examCode, userRank, item.closingRank);

    Color probColor;
    Color probBg;
    if (calculatedProb == 'HIGH') {
      probColor = const Color(0xFF3FB950);
      probBg = const Color(0xFFE6F4EA);
    } else if (calculatedProb == 'MEDIUM') {
      probColor = const Color(0xFFD29922);
      probBg = const Color(0xFFFFF3E0);
    } else {
      probColor = const Color(0xFFF85149);
      probBg = const Color(0xFFFFEBEE);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardHeader(
            item: item,
            isExpanded: isExpanded,
            isMobile: isMobile,
            calculatedProb: calculatedProb,
            probColor: probColor,
            probBg: probBg,
            leadingOverride: leadingOverride,
            trailingActions: trailingActions,
            showExpandCollapse: showExpandCollapse,
            isCompact: isCompact,
            isReorderable: isReorderable,
          ),

          if (isMobile)
            _buildMobileBranchDetail(item, isCompact: isCompact),

          if (isExpanded) ...[
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            _buildExpandedStatItems(item, isCompact: isCompact),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            _buildExpandedRanksTable(item, isCompact: isCompact),
          ]
        ],
      ),
    );
  }

  Widget _buildCardHeader({
    required College item,
    required bool isExpanded,
    required bool isMobile,
    required String calculatedProb,
    required Color probColor,
    required Color probBg,
    Widget? leadingOverride,
    List<Widget>? trailingActions,
    bool showExpandCollapse = true,
    bool isCompact = false,
    bool isReorderable = false,
  }) {
    final List<Widget> actualTrailingActions = trailingActions ?? [
      IconButton(
        icon: Icon(
          _shortlistedColleges.any((c) => c.name == item.name && c.branch == item.branch)
              ? Icons.bookmark
              : Icons.bookmark_border,
          color: _shortlistedColleges.any((c) => c.name == item.name && c.branch == item.branch)
              ? const Color(0xFF94A3B8)
              : const Color(0xFF2563EB),
        ),
        onPressed: _shortlistedColleges.any((c) => c.name == item.name && c.branch == item.branch)
            ? null
            : () {
                setState(() {
                  _shortlistedColleges.add(item);
                  if (!_orderedColleges.any((c) => c.name == item.name && c.branch == item.branch)) {
                    _orderedColleges.add(item);
                  }
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${item.name} (${item.branch}) shortlisted!'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
      ),
    ];

    final tapHandler = showExpandCollapse
        ? () {
            setState(() {
              if (isExpanded) {
                _expandedColleges.remove(item.name);
              } else {
                _expandedColleges.add(item.name);
              }
            });
          }
        : null;

    final Widget headerContent = Padding(
      padding: EdgeInsets.all(isCompact ? 10.0 : 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          leadingOverride ?? CircleAvatar(
            radius: isCompact ? 16 : 20,
            backgroundColor: const Color(0xFFEFF6FF),
            child: Text(
              item.name.split(' ').lastWhere((w) => w.length > 2, orElse: () => 'NIT')[0],
              style: TextStyle(
                color: const Color(0xFF2563EB), 
                fontWeight: FontWeight.bold,
                fontSize: isCompact ? 12 : 14,
              ),
            ),
          ),
          SizedBox(width: isCompact ? 8 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: isCompact ? 11 : (isMobile ? 13 : 15),
                    color: const Color(0xFF0F172A),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 12, color: Color(0xFF64748B)),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        item.state,
                        style: TextStyle(
                          color: const Color(0xFF64748B), 
                          fontSize: isCompact ? 9 : 11, 
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),

          if (!isMobile) ...[
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.branch,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF334155)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Type: ${item.type}',
                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],

          SizedBox(width: isCompact ? 8 : 16),

          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isCompact ? 100 : 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: isCompact ? 6 : 8, vertical: isCompact ? 2 : 4),
                  decoration: BoxDecoration(
                    color: probBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: probColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    isCompact ? calculatedProb : '$calculatedProb Probability',
                    style: TextStyle(
                      color: probColor,
                      fontWeight: FontWeight.bold,
                      fontSize: isCompact ? 9 : 10,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Closing Rank: ${item.closingRank}',
                  style: TextStyle(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w800,
                    fontSize: isCompact ? 10 : 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: isCompact ? 6 : 10),
          ...actualTrailingActions,
          if (showExpandCollapse) ...[
            const SizedBox(width: 4),
            Icon(
              isExpanded ? Icons.expand_less : Icons.expand_more,
              color: const Color(0xFF64748B),
            ),
          ],
        ],
      ),
    );

    if (isReorderable) {
      return GestureDetector(
        onTap: tapHandler,
        behavior: HitTestBehavior.opaque,
        child: headerContent,
      );
    }

    return InkWell(
      onTap: tapHandler,
      child: headerContent,
    );
  }

  Widget _buildMobileBranchDetail(College item, {bool isCompact = false}) {
    return Padding(
      padding: EdgeInsets.only(
        left: isCompact ? 10.0 : 16.0, 
        right: isCompact ? 10.0 : 16.0, 
        bottom: isCompact ? 8.0 : 12.0,
      ),
      child: Text(
        'Branch: ${item.branch} (${item.type})',
        style: TextStyle(
          fontSize: isCompact ? 10 : 11, 
          color: const Color(0xFF475569), 
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildExpandedStatItems(College item, {bool isCompact = false}) {
    return Padding(
      padding: EdgeInsets.all(isCompact ? 10.0 : 16.0),
      child: Wrap(
        spacing: isCompact ? 8 : 12,
        runSpacing: isCompact ? 8 : 12,
        alignment: WrapAlignment.spaceBetween,
        children: [
          if (_examConfig?.hasPlacementStats == true) ...[
            _buildStatItem('Average Package', '${item.avgPackage} LPA', isCompact: isCompact),
            _buildStatItem('Highest Package', '${item.highestPackage} LPA', isCompact: isCompact),
            _buildStatItem('Placement', '${item.placementRate}%', isCompact: isCompact),
          ],
          _buildStatItem('Seats', '${item.seats}', isCompact: isCompact),
          _buildStatItem('College Type', item.type, isCompact: isCompact),
        ],
      ),
    );
  }

  Widget _buildExpandedRanksTable(College item, {bool isCompact = false}) {
    return Padding(
      padding: EdgeInsets.all(isCompact ? 10.0 : 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Round-wise Closing Rank',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isCompact ? 11 : 13,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),

          item.roundRanks.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'No round-wise data available', 
                    style: TextStyle(
                      color: const Color(0xFF64748B), 
                      fontSize: isCompact ? 9 : 11,
                    ),
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Table(
                    defaultColumnWidth: FixedColumnWidth(isCompact ? 80.0 : 110.0),
                    border: TableBorder.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    children: [
                      TableRow(
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8FAFC),
                        ),
                        children: List.generate(7, (idx) {
                          return Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: isCompact ? 6.0 : 10.0, 
                              horizontal: isCompact ? 4.0 : 8.0,
                            ),
                            child: Center(
                              child: Text(
                                'Round ${idx + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: isCompact ? 9 : 11,
                                  color: const Color(0xFF475569),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      TableRow(
                        children: item.roundRanks.map((r) {
                          return Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: isCompact ? 6.0 : 8.0, 
                              horizontal: isCompact ? 2.0 : 4.0,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Opening', 
                                  style: TextStyle(
                                    fontSize: isCompact ? 8 : 9, 
                                    color: const Color(0xFF94A3B8),
                                  ),
                                ),
                                Text(
                                  '${r.opening}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold, 
                                    fontSize: isCompact ? 10 : 11, 
                                    color: const Color(0xFF334155),
                                  ),
                                ),
                                SizedBox(height: isCompact ? 2 : 4),
                                Text(
                                  'Closing', 
                                  style: TextStyle(
                                    fontSize: isCompact ? 8 : 9, 
                                    color: const Color(0xFF94A3B8),
                                  ),
                                ),
                                Text(
                                  '${r.closing}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold, 
                                    fontSize: isCompact ? 10 : 11, 
                                    color: const Color(0xFF1E3A8A),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, {bool isCompact = false}) {
    return Container(
      constraints: BoxConstraints(minWidth: isCompact ? 90 : 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label, 
            style: TextStyle(
              color: const Color(0xFF64748B), 
              fontSize: isCompact ? 8 : 10,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              fontSize: isCompact ? 11 : 14, 
              color: const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterPagination(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 768;

    final infoText = Text(
      'Showing 1 to ${_filteredColleges.length > 10 ? 10 : _filteredColleges.length} of ${_filteredColleges.length} results',
      style: const TextStyle(
        color: Color(0xFF64748B),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );

    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _pageButton(Icons.chevron_left, enabled: false),
        const SizedBox(width: 4),
        _pageButtonText('1', active: true),
        const SizedBox(width: 4),
        _pageButtonText('2'),
        const SizedBox(width: 4),
        _pageButtonText('3'),
        const SizedBox(width: 4),
        const Text('...', style: TextStyle(color: Color(0xFF64748B))),
        const SizedBox(width: 4),
        _pageButtonText('14'),
        const SizedBox(width: 4),
        _pageButton(Icons.chevron_right, enabled: true),
      ],
    );

    if (isMobile) {
      return Column(
        children: [
          infoText,
          const SizedBox(height: 16),
          controls,
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        infoText,
        controls,
      ],
    );
  }

  Widget _pageButton(IconData icon, {required bool enabled}) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 16,
          color: enabled ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
        ),
      ),
    );
  }

  Widget _pageButtonText(String text, {bool active = false}) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: active ? const Color(0xFF2563EB) : Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: active ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0)),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: active ? Colors.white : const Color(0xFF334155),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  // --- NEW TABS IMPLEMENTATION ---
  Widget _buildShortlistedTab(BuildContext context) {
    if (_shortlistedColleges.isEmpty) {
      return Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Padding(
          padding: EdgeInsets.all(40.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bookmark_border, size: 48, color: Color(0xFF64748B)),
                SizedBox(height: 12),
                Text(
                  'No colleges shortlisted yet.',
                  style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 4),
                Text(
                  'Shortlist colleges from the "Predicted Colleges" tab.',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _shortlistedColleges.length,
      separatorBuilder: (ctx, i) => const SizedBox(height: 12),
      itemBuilder: (ctx, i) {
        final item = _shortlistedColleges[i];
        final isExpanded = _expandedColleges.contains(item.name);
        return _buildCollegeCard(
          item,
          isExpanded,
          _session!.rank,
          trailingActions: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              tooltip: 'Remove from Shortlist',
              onPressed: () {
                setState(() {
                  _shortlistedColleges.removeWhere((c) => c.name == item.name && c.branch == item.branch);
                  _orderedColleges.removeWhere((c) => c.name == item.name && c.branch == item.branch);
                  _compareColleges.removeWhere((c) => c.name == item.name && c.branch == item.branch);
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${item.name} removed from shortlist.')),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildComparePlaceholderRow(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 768;

    final children = List.generate(3, (index) {
      if (index < _compareColleges.length) {
        final college = _compareColleges[index];

        final cardContent = _buildCollegeCard(
          college,
          true, // always expanded
          _session!.rank,
          showExpandCollapse: false,
          isCompact: true,
          trailingActions: [
            IconButton(
              icon: const Icon(Icons.close, size: 18, color: Color(0xFF94A3B8)),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                setState(() {
                  _compareColleges.removeWhere((c) => c.name == college.name && c.branch == college.branch);
                });
              },
            ),
          ],
        );

        return isMobile ? SizedBox(width: 280, child: cardContent) : Expanded(child: cardContent);
      } else {
        final placeholderContent = Container(
          height: 250,
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFCBD5E1),
              width: 1.5,
              style: BorderStyle.solid,
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_chart, color: Color(0xFF94A3B8), size: 32),
                SizedBox(height: 8),
                Text(
                  'Add to Compare',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );

        return isMobile ? SizedBox(width: 280, child: placeholderContent) : Expanded(child: placeholderContent);
      }
    });

    if (isMobile) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children.expand((child) => [child, const SizedBox(width: 10)]).toList()
            ..removeLast(),
        ),
      );
    } else {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children.expand((child) => [child, const SizedBox(width: 12)]).toList()
          ..removeLast(),
      );
    }
  }

  Widget _buildOrderCollegesTab(BuildContext context) {
    if (_orderedColleges.isEmpty) {
      return Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Padding(
          padding: EdgeInsets.all(40.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.sort, size: 48, color: Color(0xFF64748B)),
                SizedBox(height: 12),
                Text(
                  'No shortlisted colleges to order.',
                  style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 4),
                Text(
                  'Shortlist colleges first from the "Predicted Colleges" tab.',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Compare Colleges (Select up to 3)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 8),
        _buildComparePlaceholderRow(context),
        const SizedBox(height: 16),
        const Divider(color: Color(0xFFE2E8F0), height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Drag tiles up/down to reorder',
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontStyle: FontStyle.italic),
            ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _orderedColleges.sort((a, b) {
                        final probA = StaticisService.getProbability(_session!.examCode, _session!.rank, a.closingRank);
                        final probB = StaticisService.getProbability(_session!.examCode, _session!.rank, b.closingRank);
                        final valA = probA == 'LOW' ? 0 : (probA == 'MEDIUM' ? 1 : 2);
                        final valB = probB == 'LOW' ? 0 : (probB == 'MEDIUM' ? 1 : 2);
                        final cmp = valA.compareTo(valB);
                        if (cmp != 0) return cmp;
                        return a.closingRank.compareTo(b.closingRank);
                      });
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Order reset to default (Low to High probability).')),
                    );
                  },
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Clear'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _exportPdf,
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('Export PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            )
          ],
        ),
        const SizedBox(height: 12),
        Theme(
          data: Theme.of(context).copyWith(
            canvasColor: Colors.transparent,
          ),
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _orderedColleges.length,
            onReorder: _onReorder,
            itemBuilder: (context, index) {
              final college = _orderedColleges[index];
              final isExpanded = _expandedColleges.contains(college.name);

              final cardWidget = _buildCollegeCard(
                college,
                isExpanded,
                _session!.rank,
                isReorderable: true,
                leadingOverride: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ReorderableDragStartListener(
                      index: index,
                      child: const Icon(Icons.drag_handle, color: Color(0xFF94A3B8)),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: const Color(0xFFEFF6FF),
                      radius: 12,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                      ),
                    ),
                  ],
                ),
                trailingActions: [
                  IconButton(
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      _compareColleges.any((c) => c.name == college.name && c.branch == college.branch)
                          ? Icons.compare_arrows
                          : Icons.add_chart,
                      color: _compareColleges.any((c) => c.name == college.name && c.branch == college.branch)
                          ? Colors.green
                          : const Color(0xFF2563EB),
                      size: 20,
                    ),
                    tooltip: _compareColleges.any((c) => c.name == college.name && c.branch == college.branch)
                        ? 'Remove from Compare'
                        : 'Add to Compare',
                    onPressed: () {
                      setState(() {
                        final isCompared = _compareColleges.any((c) => c.name == college.name && c.branch == college.branch);
                        if (isCompared) {
                          _compareColleges.removeWhere((c) => c.name == college.name && c.branch == college.branch);
                        } else {
                          if (_compareColleges.length >= 3) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('You can add up to 3 colleges to compare!')),
                            );
                          } else {
                            _compareColleges.add(college);
                          }
                        }
                      });
                    },
                  ),
                ],
              );

              return ReorderableDragStartListener(
                key: ValueKey('${college.name}_${college.branch}'),
                index: index,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: cardWidget,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final College item = _orderedColleges.removeAt(oldIndex);
      _orderedColleges.insert(newIndex, item);
    });
  }

  Future<void> _exportPdf() async {
    final pdf = pw.Document();
    
    final studentName = _studentName;

    pw.MemoryImage? logoImage;
    try {
      final logoBytes = await rootBundle.load('assets/data/images/logo.png');
      logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());
    } catch (e) {
      debugPrint('Error loading logo for PDF: $e');
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(bottom: 20.0),
            padding: const pw.EdgeInsets.only(bottom: 10.0),
            decoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(width: 1.0, color: PdfColors.grey300)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                if (logoImage != null)
                  pw.Image(logoImage, width: 80, height: 35, fit: pw.BoxFit.contain)
                else
                  pw.Text(
                    'NexPredictor',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                pw.Text(
                  'Student: $studentName',
                  style: pw.TextStyle(
                    fontSize: 12,
                    color: PdfColors.grey700,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
        footer: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(top: 20.0),
            padding: const pw.EdgeInsets.only(top: 10.0),
            decoration: const pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(width: 1.0, color: PdfColors.grey300)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Generated via NexPredictor',
                  style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500),
                ),
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500),
                ),
              ],
            ),
          );
        },
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              text: 'Preferred College Choice List',
              textStyle: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Here is the list of your shortlisted colleges ordered by preference (low to high probability first, or custom ordered).',
              style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800),
            ),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              columnWidths: const <int, pw.TableColumnWidth>{
                0: pw.IntrinsicColumnWidth(),
                1: pw.FlexColumnWidth(3),
                2: pw.FlexColumnWidth(2),
                3: pw.IntrinsicColumnWidth(),
                4: pw.IntrinsicColumnWidth(),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text('Preference', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text('College Name', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text('Branch', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text('Probability', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text('Closing Rank', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ),
                  ],
                ),
                ...List.generate(_orderedColleges.length, (index) {
                  final college = _orderedColleges[index];
                  final prob = StaticisService.getProbability(_session!.examCode, _session!.rank, college.closingRank);
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text('${index + 1}', style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(college.name, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(college.branch, style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(prob, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text('${college.closingRank}', style: const pw.TextStyle(fontSize: 9)),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'NexPredictor_ChoiceList_${studentName.replaceAll(' ', '_')}.pdf',
    );
  }
}