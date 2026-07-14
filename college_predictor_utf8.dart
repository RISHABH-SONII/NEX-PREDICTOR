import 'package:flutter/material.dart';

class College {
  final String name;
  final String state;
  final String branch;
  final String type; // NIT, IIIT, GFTI, Central University, Others
  final String probability; // HIGH, MEDIUM, LOW
  final int closingRank;
  final double avgPackage;
  final double highestPackage;
  final double placementRate;
  final int seats;
  final List<RoundRank> roundRanks;

  const College({
    required this.name,
    required this.state,
    required this.branch,
    required this.type,
    required this.probability,
    required this.closingRank,
    required this.avgPackage,
    required this.highestPackage,
    required this.placementRate,
    required this.seats,
    required this.roundRanks,
  });
}

class RoundRank {
  final int roundNo;
  final int opening;
  final int closing;

  const RoundRank({
    required this.roundNo,
    required this.opening,
    required this.closing,
  });
}

class CollegePredictorScreen extends StatefulWidget {
  const CollegePredictorScreen({super.key});

  @override
  State<CollegePredictorScreen> createState() => _CollegePredictorScreenState();
}

class _CollegePredictorScreenState extends State<CollegePredictorScreen> {
  // Filter States
  bool _showFilters = true;
  String _searchQuery = '';
  String _branchSearchQuery = '';
  String _stateSearchQuery = '';
  
  final Set<String> _selectedCollegeTypes = {'NIT', 'IIIT', 'GFTI'};
  final Set<String> _selectedDurations = {'4 Years'};
  final Set<String> _selectedDegrees = {'B.Tech'};
  final Set<String> _selectedBranches = {
    'Computer Science & Allied Branches',
    'Electronics & Electrical Branches'
  };
  final Set<String> _selectedStates = {'Near My State'};
  
  RangeValues _placementRange = const RangeValues(40.0, 90.0);
  RangeValues _packageRange = const RangeValues(5.0, 30.0);

  String _sortBy = 'Closing Rank (Low to High)';
  int _currentPage = 1;
  String _activeTab = 'Predicted Colleges';

  // Expanded items state tracker
  final Set<String> _expandedColleges = {'National Institute of Technology, Tiruchirappalli'};

  // Mock database list
  final List<College> _allColleges = [
    const College(
      name: 'National Institute of Technology, Tiruchirappalli',
      state: 'Tamil Nadu',
      branch: 'Civil Engineering',
      type: 'NIT',
      probability: 'HIGH',
      closingRank: 13800,
      avgPackage: 12.9,
      highestPackage: 52.8,
      placementRate: 79.8,
      seats: 60,
      roundRanks: [
        RoundRank(roundNo: 1, opening: 4970, closing: 10234),
        RoundRank(roundNo: 2, opening: 5300, closing: 12500),
        RoundRank(roundNo: 3, opening: 6100, closing: 14700),
        RoundRank(roundNo: 4, opening: 6800, closing: 16100),
        RoundRank(roundNo: 5, opening: 7400, closing: 16850),
        RoundRank(roundNo: 6, opening: 8200, closing: 17304),
        RoundRank(roundNo: 7, opening: 9100, closing: 18020),
      ],
    ),
    const College(
      name: 'National Institute of Technology, Warangal',
      state: 'Telangana',
      branch: 'Electrical Engineering',
      type: 'NIT',
      probability: 'MEDIUM',
      closingRank: 14850,
      avgPackage: 15.2,
      highestPackage: 88.0,
      placementRate: 91.2,
      seats: 80,
      roundRanks: [
        RoundRank(roundNo: 1, opening: 6100, closing: 11200),
        RoundRank(roundNo: 2, opening: 6500, closing: 12400),
        RoundRank(roundNo: 3, opening: 7200, closing: 13100),
        RoundRank(roundNo: 4, opening: 8000, closing: 13900),
        RoundRank(roundNo: 5, opening: 8800, closing: 14300),
        RoundRank(roundNo: 6, opening: 9400, closing: 14650),
        RoundRank(roundNo: 7, opening: 10200, closing: 14850),
      ],
    ),
    const College(
      name: 'National Institute of Technology, Calicut',
      state: 'Kerala',
      branch: 'Mechanical Engineering',
      type: 'NIT',
      probability: 'HIGH',
      closingRank: 15230,
      avgPackage: 10.5,
      highestPackage: 45.0,
      placementRate: 84.5,
      seats: 95,
      roundRanks: [
        RoundRank(roundNo: 1, opening: 7100, closing: 12800),
        RoundRank(roundNo: 2, opening: 7800, closing: 13400),
        RoundRank(roundNo: 3, opening: 8400, closing: 14100),
        RoundRank(roundNo: 4, opening: 9000, closing: 14600),
        RoundRank(roundNo: 5, opening: 9800, closing: 14900),
        RoundRank(roundNo: 6, opening: 10500, closing: 15100),
        RoundRank(roundNo: 7, opening: 11200, closing: 15230),
      ],
    ),
    const College(
      name: 'Indian Institute of Information Technology, Bangalore',
      state: 'Karnataka',
      branch: 'Computer Science and Engineering',
      type: 'IIIT',
      probability: 'HIGH',
      closingRank: 15890,
      avgPackage: 30.8,
      highestPackage: 78.0,
      placementRate: 98.5,
      seats: 120,
      roundRanks: [
        RoundRank(roundNo: 1, opening: 8200, closing: 12900),
        RoundRank(roundNo: 2, opening: 8900, closing: 13500),
        RoundRank(roundNo: 3, opening: 9500, closing: 14200),
        RoundRank(roundNo: 4, opening: 10200, closing: 14900),
        RoundRank(roundNo: 5, opening: 11100, closing: 15300),
        RoundRank(roundNo: 6, opening: 12000, closing: 15600),
        RoundRank(roundNo: 7, opening: 12900, closing: 15890),
      ],
    ),
    const College(
      name: 'National Institute of Technology, Surathkal',
      state: 'Karnataka',
      branch: 'Electronics and Communication Engineering',
      type: 'NIT',
      probability: 'MEDIUM',
      closingRank: 16240,
      avgPackage: 18.2,
      highestPackage: 54.5,
      placementRate: 93.0,
      seats: 75,
      roundRanks: [
        RoundRank(roundNo: 1, opening: 6500, closing: 11800),
        RoundRank(roundNo: 2, opening: 7200, closing: 12900),
        RoundRank(roundNo: 3, opening: 8000, closing: 13800),
        RoundRank(roundNo: 4, opening: 8700, closing: 14600),
        RoundRank(roundNo: 5, opening: 9500, closing: 15300),
        RoundRank(roundNo: 6, opening: 10200, closing: 15900),
        RoundRank(roundNo: 7, opening: 11000, closing: 16240),
      ],
    ),
    const College(
      name: 'Indian Institute of Information Technology, Allahabad',
      state: 'Uttar Pradesh',
      branch: 'Information Technology',
      type: 'IIIT',
      probability: 'LOW',
      closingRank: 9800,
      avgPackage: 25.8,
      highestPackage: 102.5,
      placementRate: 97.2,
      seats: 110,
      roundRanks: [
        RoundRank(roundNo: 1, opening: 4200, closing: 6800),
        RoundRank(roundNo: 2, opening: 4800, closing: 7500),
        RoundRank(roundNo: 3, opening: 5400, closing: 8200),
        RoundRank(roundNo: 4, opening: 6100, closing: 8900),
        RoundRank(roundNo: 5, opening: 6800, closing: 9300),
        RoundRank(roundNo: 6, opening: 7400, closing: 9600),
        RoundRank(roundNo: 7, opening: 8100, closing: 9800),
      ],
    ),
    const College(
      name: 'Malaviya National Institute of Technology, Jaipur',
      state: 'Rajasthan',
      branch: 'Chemical Engineering',
      type: 'NIT',
      probability: 'HIGH',
      closingRank: 18200,
      avgPackage: 9.2,
      highestPackage: 38.0,
      placementRate: 78.5,
      seats: 70,
      roundRanks: [
        RoundRank(roundNo: 1, opening: 9100, closing: 13800),
        RoundRank(roundNo: 2, opening: 9900, closing: 14700),
        RoundRank(roundNo: 3, opening: 10800, closing: 15600),
        RoundRank(roundNo: 4, opening: 11700, closing: 16400),
        RoundRank(roundNo: 5, opening: 12600, closing: 17100),
        RoundRank(roundNo: 6, opening: 13500, closing: 17800),
        RoundRank(roundNo: 7, opening: 14400, closing: 18200),
      ],
    ),
  ];

  // Helper to check if item matches the selected branch types
  bool _matchesBranchFilter(String branch) {
    if (_selectedBranches.isEmpty) return true;
    
    final lower = branch.toLowerCase();
    bool matchesCs = _selectedBranches.contains('Computer Science & Allied Branches') && 
        (lower.contains('computer') || lower.contains('information') || lower.contains('cse') || lower.contains('it'));
    bool matchesEe = _selectedBranches.contains('Electronics & Electrical Branches') &&
        (lower.contains('electrical') || lower.contains('electronics') || lower.contains('ece') || lower.contains('ee'));
    bool matchesMech = _selectedBranches.contains('Mechanical & Industrial Branches') &&
        (lower.contains('mechanical') || lower.contains('industrial') || lower.contains('production'));
    bool matchesCivil = _selectedBranches.contains('Civil & Chemical') &&
        (lower.contains('civil') || lower.contains('chemical'));
    
    // If no criteria matched, check if none are selected, else check matches
    return matchesCs || matchesEe || matchesMech || matchesCivil;
  }

  // Get active filtered colleges
  List<College> get _filteredColleges {
    return _allColleges.where((college) {
      // General Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!college.name.toLowerCase().contains(query) && 
            !college.branch.toLowerCase().contains(query)) {
          return false;
        }
      }

      // College Type filter
      if (_selectedCollegeTypes.isNotEmpty && !_selectedCollegeTypes.contains(college.type)) {
        return false;
      }

      // Branch filter
      if (!_matchesBranchFilter(college.branch)) {
        return false;
      }

      // State filter
      if (_selectedStates.contains('Near My State')) {
        // Assume Karnataka, Kerala, Tamil Nadu, Telangana are near
        final nearStates = {'Karnataka', 'Kerala', 'Tamil Nadu', 'Telangana'};
        if (!nearStates.contains(college.state)) {
          return false;
        }
      }

      // Package and Placement range filters
      if (college.avgPackage < _packageRange.start || college.avgPackage > _packageRange.end) {
        return false;
      }
      if (college.placementRate < _placementRange.start || college.placementRate > _placementRange.end) {
        return false;
      }

      return true;
    }).toList()
      ..sort((a, b) {
        if (_sortBy == 'Closing Rank (Low to High)') {
          return a.closingRank.compareTo(b.closingRank);
        } else if (_sortBy == 'Closing Rank (High to Low)') {
          return b.closingRank.compareTo(a.closingRank);
        } else if (_sortBy == 'Average Package (High to Low)') {
          return b.avgPackage.compareTo(a.avgPackage);
        } else {
          return a.name.compareTo(b.name);
        }
      });
  }

  void _clearAllFilters() {
    setState(() {
      _selectedCollegeTypes.clear();
      _selectedDurations.clear();
      _selectedDegrees.clear();
      _selectedBranches.clear();
      _selectedStates.clear();
      _placementRange = const RangeValues(0.0, 100.0);
      _packageRange = const RangeValues(0.0, 50.0);
      _searchQuery = '';
      _branchSearchQuery = '';
      _stateSearchQuery = '';
    });
  }

  int get _appliedFiltersCount {
    int count = 0;
    if (_selectedCollegeTypes.isNotEmpty) count++;
    if (_selectedDurations.isNotEmpty) count++;
    if (_selectedDegrees.isNotEmpty) count++;
    if (_selectedBranches.isNotEmpty) count++;
    if (_selectedStates.isNotEmpty) count++;
    if (_placementRange.start > 0 || _placementRange.end < 100) count++;
    if (_packageRange.start > 0 || _packageRange.end < 50) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    // Override the theme local to this screen so it matches the light-mode Reference image
    return Theme(
      data: ThemeData.light().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          primary: const Color(0xFF2563EB),
          surface: Colors.white,
          background: const Color(0xFFF6F8FA),
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F8FA),
        useMaterial3: true,
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // 1. Top Header Banner
              _buildTopHeader(context),
              
              // Main content area
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 2. User Criteria banner
                        _buildUserCriteriaBanner(context),
                        const SizedBox(height: 16),

                        // 3. Navigation Tabs
                        _buildNavigationTabs(context),
                        const SizedBox(height: 16),

                        // 4. Control panel (Filters toggles, Search, Legend)
                        _buildControlPanelHeader(context),
                        const SizedBox(height: 12),

                        // 5. Collapsible Filter Customization Panel
                        if (_showFilters) ...[
                          _buildFilterPanel(context),
                          const SizedBox(height: 16),
                        ],

                        // 6. Quick Chips Row
                        _buildQuickChipsRow(context),
                        const SizedBox(height: 16),

                        // 7. Results Overview & Sort Dropdown
                        _buildResultsOverview(context),
                        const SizedBox(height: 12),

                        // 8. Results List
                        _buildResultsList(context),
                        const SizedBox(height: 20),

                        // 9. Footer & Pagination
                        _buildFooterPagination(context),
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

  // Header Logo and Settings Icon
  Widget _buildTopHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // Hexagon-like icon for NexPredictor
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.auto_graph_outlined,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'NexPredictor',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Color(0xFF64748B)),
                onPressed: () {},
                tooltip: 'Settings',
              ),
              IconButton(
                icon: const Icon(Icons.logout_outlined, color: Color(0xFF64748B)),
                onPressed: () {
                  // Direct logout to Login Page
                  Navigator.pushReplacementNamed(context, '/');
                },
                tooltip: 'Logout',
              ),
            ],
          )
        ],
      ),
    );
  }

  // User Criteria Gradient Banner
  Widget _buildUserCriteriaBanner(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 768;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB), Color(0xFF4F46E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            'JEE Main 2026 College Predictor (JoSAA)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          
          // Responsive layout for Cards
          isMobile
              ? Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _buildCriteriaCard('Rank', '13000', Icons.bar_chart_outlined)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildCriteriaCard('Category', 'General', Icons.person_outline)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _buildCriteriaCard('Domicile State', 'Karnataka', Icons.location_on_outlined)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildCriteriaCard('Gender', 'Male', Icons.face_outlined)),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: _buildCriteriaCard('Rank', '13000', Icons.bar_chart_outlined)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildCriteriaCard('Category', 'General', Icons.person_outline)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildCriteriaCard('Domicile State', 'Karnataka', Icons.location_on_outlined)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildCriteriaCard('Gender', 'Male', Icons.face_outlined)),
                  ],
                ),
          
          const SizedBox(height: 20),
          
          // Action Button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white60, width: 1),
              backgroundColor: Colors.white.withOpacity(0.08),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text('Edit Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            onPressed: () {},
          )
        ],
      ),
    );
  }

  Widget _buildCriteriaCard(String label, String value, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white.withOpacity(0.16),
            radius: 18,
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11),
                ),
                Text(
                  value,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  // Navigation Tabs row
  Widget _buildNavigationTabs(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 768;

    final tabs = ['Predicted Colleges', 'Shortlisted', 'Compare', 'Insights'];
    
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

  // Control panel Header: Hide Filters, Applied count, Search, and Probability Legend
  Widget _buildControlPanelHeader(BuildContext context) {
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
        onChanged: (val) {
          setState(() {
            _searchQuery = val;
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

  // Collapsible Filter Customization Panel
  Widget _buildFilterPanel(BuildContext context) {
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
          // Columns Layout
          isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildFilterColumn('College Type', ['NIT', 'IIIT', 'GFTI', 'NIELIT', 'Central University', 'Others'], _selectedCollegeTypes)),
                    _verticalDivider(),
                    Expanded(child: _buildFilterColumn('Course Duration', ['4 Years', '5 Years'], _selectedDurations)),
                    _verticalDivider(),
                    Expanded(child: _buildFilterColumn('Degree', ['B.Tech', 'B.Sc + M.Sc', 'B.Tech + M.Tech', 'B.Tech + MBA', 'B.Des'], _selectedDegrees)),
                    _verticalDivider(),
                    Expanded(child: _buildFilterSearchColumn('Branch Types', ['Computer Science & Allied Branches', 'Electronics & Electrical Branches', 'Mechanical & Industrial Branches', 'Civil & Chemical', 'Architecture', 'Biotechnology, Biomedical & Life Sciences'], _selectedBranches, _branchSearchQuery, (val) => setState(() => _branchSearchQuery = val))),
                    _verticalDivider(),
                    Expanded(child: _buildFilterSearchColumn('College State', ['Near My State', 'Andaman and Nicobar Islands', 'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar'], _selectedStates, _stateSearchQuery, (val) => setState(() => _stateSearchQuery = val))),
                  ],
                )
              : isTablet
                  ? Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildFilterColumn('College Type', ['NIT', 'IIIT', 'GFTI', 'NIELIT', 'Central University', 'Others'], _selectedCollegeTypes)),
                            _verticalDivider(),
                            Expanded(child: _buildFilterColumn('Course Duration', ['4 Years', '5 Years'], _selectedDurations)),
                          ],
                        ),
                        const Divider(height: 32, color: Color(0xFFE2E8F0)),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildFilterColumn('Degree', ['B.Tech', 'B.Sc + M.Sc', 'B.Tech + M.Tech', 'B.Tech + MBA', 'B.Des'], _selectedDegrees)),
                            _verticalDivider(),
                            Expanded(child: _buildFilterSearchColumn('Branch Types', ['Computer Science & Allied Branches', 'Electronics & Electrical Branches', 'Mechanical & Industrial Branches', 'Civil & Chemical', 'Architecture', 'Biotechnology, Biomedical & Life Sciences'], _selectedBranches, _branchSearchQuery, (val) => setState(() => _branchSearchQuery = val))),
                          ],
                        ),
                        const Divider(height: 32, color: Color(0xFFE2E8F0)),
                        _buildFilterSearchColumn('College State', ['Near My State', 'Andaman and Nicobar Islands', 'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar'], _selectedStates, _stateSearchQuery, (val) => setState(() => _stateSearchQuery = val)),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildFilterExpansionTile('College Type', ['NIT', 'IIIT', 'GFTI', 'NIELIT', 'Central University', 'Others'], _selectedCollegeTypes),
                        _buildFilterExpansionTile('Course Duration', ['4 Years', '5 Years'], _selectedDurations),
                        _buildFilterExpansionTile('Degree', ['B.Tech', 'B.Sc + M.Sc', 'B.Tech + M.Tech', 'B.Tech + MBA', 'B.Des'], _selectedDegrees),
                        _buildFilterExpansionTile('Branch Types', ['Computer Science & Allied Branches', 'Electronics & Electrical Branches', 'Mechanical & Industrial Branches', 'Civil & Chemical', 'Architecture', 'Biotechnology, Biomedical & Life Sciences'], _selectedBranches, hasSearch: true, searchQuery: _branchSearchQuery, onSearch: (val) => setState(() => _branchSearchQuery = val)),
                        _buildFilterExpansionTile('College State', ['Near My State', 'Andaman and Nicobar Islands', 'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar'], _selectedStates, hasSearch: true, searchQuery: _stateSearchQuery, onSearch: (val) => setState(() => _stateSearchQuery = val)),
                      ],
                    ),

          const Divider(height: 32, color: Color(0xFFE2E8F0)),

          // Range Sliders Row
          width >= 800
              ? Row(
                  children: [
                    Expanded(child: _buildSliderColumn('Placement (Min %)', _placementRange, 0, 100, '%', (v) => setState(() => _placementRange = v))),
                    const SizedBox(width: 40),
                    Expanded(child: _buildSliderColumn('Average Package (Min LPA)', _packageRange, 0, 50, ' LPA', (v) => setState(() => _packageRange = v))),
                  ],
                )
              : Column(
                  children: [
                    _buildSliderColumn('Placement (Min %)', _placementRange, 0, 100, '%', (v) => setState(() => _placementRange = v)),
                    const SizedBox(height: 16),
                    _buildSliderColumn('Average Package (Min LPA)', _packageRange, 0, 50, ' LPA', (v) => setState(() => _packageRange = v)),
                  ],
                ),

          const Divider(height: 32, color: Color(0xFFE2E8F0)),

          // Actions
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
                  setState(() {
                    // Trigger rebuild with current filter settings
                  });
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

  // Filter components: checkbox lists
  Widget _buildFilterColumn(String title, List<String> options, Set<String> selection) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)), overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.info_outline, size: 12, color: Color(0xFF94A3B8)),
          ],
        ),
        const SizedBox(height: 12),
        ...options.map((opt) {
          final selected = selection.contains(opt);
          return Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: selected,
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        selection.add(opt);
                      } else {
                        selection.remove(opt);
                      }
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(opt, style: const TextStyle(fontSize: 12, color: Color(0xFF334155)), overflow: TextOverflow.ellipsis),
              ),
            ],
          );
        }),
      ],
    );
  }

  // Filter columns with a search field
  Widget _buildFilterSearchColumn(String title, List<String> options, Set<String> selection, String query, ValueChanged<String> onQueryChange) {
    final filteredOptions = options.where((o) => o.toLowerCase().contains(query.toLowerCase())).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)), overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.info_outline, size: 12, color: Color(0xFF94A3B8)),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 32,
          child: TextField(
            onChanged: onQueryChange,
            decoration: InputDecoration(
              hintText: 'Search...',
              prefixIcon: const Icon(Icons.search, size: 14, color: Color(0xFF94A3B8)),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 120,
          child: SingleChildScrollView(
            child: Column(
              children: filteredOptions.map((opt) {
                final selected = selection.contains(opt);
                return Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: selected,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              selection.add(opt);
                            } else {
                              selection.remove(opt);
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        opt,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // Accordion version of filter columns for mobile
  Widget _buildFilterExpansionTile(String title, List<String> options, Set<String> selection, {bool hasSearch = false, String searchQuery = '', ValueChanged<String>? onSearch}) {
    return ExpansionTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        if (hasSearch && onSearch != null) ...[
          TextField(
            onChanged: onSearch,
            decoration: InputDecoration(
              hintText: 'Search...',
              prefixIcon: const Icon(Icons.search, size: 14),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
        ],
        ...options.where((o) => !hasSearch || o.toLowerCase().contains(searchQuery.toLowerCase())).map((opt) {
          final selected = selection.contains(opt);
          return CheckboxListTile(
            title: Text(opt, style: const TextStyle(fontSize: 12)),
            value: selected,
            dense: true,
            onChanged: (val) {
              setState(() {
                if (val == true) {
                  selection.add(opt);
                } else {
                  selection.remove(opt);
                }
              });
            },
          );
        }),
      ],
    );
  }

  // Slider widget for placement and packages
  Widget _buildSliderColumn(String title, RangeValues values, double min, double max, String suffix, ValueChanged<RangeValues> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)), overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.info_outline, size: 12, color: Color(0xFF94A3B8)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${values.start.round()}$suffix – ${values.end.round()}$suffix',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2563EB), fontSize: 13),
            ),
          ],
        ),
        RangeSlider(
          values: values,
          min: min,
          max: max,
          divisions: max.round(),
          labels: RangeLabels(
            '${values.start.round()}$suffix',
            '${values.end.round()}$suffix',
          ),
          onChanged: onChanged,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${min.round()}$suffix', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            Text('${max.round()}$suffix+', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          ],
        )
      ],
    );
  }

  // Quick Filters row (horizontal chips list)
  Widget _buildQuickChipsRow(BuildContext context) {
    final chips = ['Top 5 NITs', 'Top 10 NITs', 'CS & IT Branches', 'Core Branches', 'Near My State'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...chips.map((chip) {
            final active = _selectedStates.contains(chip) || 
                           (chip == 'CS & IT Branches' && _selectedBranches.contains('Computer Science & Allied Branches'));
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: FilterChip(
                label: Text(chip),
                selected: active,
                onSelected: (selected) {
                  setState(() {
                    if (chip == 'CS & IT Branches') {
                      if (selected) {
                        _selectedBranches.add('Computer Science & Allied Branches');
                      } else {
                        _selectedBranches.remove('Computer Science & Allied Branches');
                      }
                    } else if (chip == 'Near My State') {
                      if (selected) {
                        _selectedStates.add('Near My State');
                      } else {
                        _selectedStates.remove('Near My State');
                      }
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

  // Count text and Sort Dropdown
  Widget _buildResultsOverview(BuildContext context) {
    final count = _filteredColleges.length;
    // Mock mapping for colleges
    final collegeCount = _filteredColleges.map((c) => c.name).toSet().length;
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
          'Average Package (High to Low)',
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

  // Predictions Results Cards List
  Widget _buildResultsList(BuildContext context) {
    final colleges = _filteredColleges;
    if (colleges.isEmpty) {
      return const Card(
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
        return _buildCollegeCard(item, isExpanded);
      },
    );
  }

  Widget _buildCollegeCard(College item, bool isExpanded) {
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 768;

    Color probColor;
    Color probBg;
    if (item.probability == 'HIGH') {
      probColor = const Color(0xFF2E7D32);
      probBg = const Color(0xFFE8F5E9);
    } else if (item.probability == 'MEDIUM') {
      probColor = const Color(0xFFE65100);
      probBg = const Color(0xFFFFF3E0);
    } else {
      probColor = const Color(0xFFC62828);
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
          // Header Summary Row
          InkWell(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedColleges.remove(item.name);
                } else {
                  _expandedColleges.add(item.name);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Circular Avatar containing stylized emblem
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFFEFF6FF),
                    child: Text(
                      item.name.split(' ').lastWhere((w) => w.length > 2, orElse: () => 'IT')[0],
                      style: const TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Title and Location
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isMobile ? 13 : 15,
                            color: const Color(0xFF0F172A),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 12, color: Color(0xFF64748B)),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                item.state,
                                style: const TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  
                  // Branch & Type (Hidden on extreme mobile widths)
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

                  const SizedBox(width: 16),
                  
                  // Probability and Closing Rank Badge
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: probBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${item.probability} Probability',
                            style: TextStyle(
                              color: probColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Rank: ${item.closingRank}',
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: const Color(0xFF64748B),
                  )
                ],
              ),
            ),
          ),
          
          // Mobile branch detail row if collapsed
          if (isMobile) 
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 12.0),
              child: Text(
                'Branch: ${item.branch} (${item.type})',
                style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.bold),
              ),
            ),

          // Expanded Contents (Stats and round-wise table)
          if (isExpanded) ...[
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            
            // 1. Stats Row
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  _buildStatItem('Average Package', '${item.avgPackage} LPA'),
                  _buildStatItem('Highest Package', '${item.highestPackage} LPA'),
                  _buildStatItem('Placement Rate', '${item.placementRate}%'),
                  _buildStatItem('Available Seats', '${item.seats}'),
                  _buildStatItem('College Type', item.type),
                ],
              ),
            ),
            
            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // 2. Round-wise table
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Round-wise Closing Rank',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  // Horizontal scrollable table wrapper for small screen widths
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Table(
                      defaultColumnWidth: const FixedColumnWidth(110.0),
                      border: TableBorder.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      children: [
                        // Headers
                        TableRow(
                          decoration: const BoxDecoration(
                            color: Color(0xFFF8FAFC),
                          ),
                          children: List.generate(7, (idx) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
                              child: Center(
                                child: Text(
                                  'Round ${idx + 1}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                        // Opening/Closing detail label rows
                        TableRow(
                          children: item.roundRanks.map((r) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('Opening', style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8))),
                                  Text(
                                    '${r.opening}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF334155)),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text('Closing', style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8))),
                                  Text(
                                    '${r.closing}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF1E3A8A)),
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
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 10)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
          ),
        ],
      ),
    );
  }

  // Footer text and Pagination
  Widget _buildFooterPagination(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 768;

    final infoText = Text(
      'Showing 1 to 10 of 137 results',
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
}
