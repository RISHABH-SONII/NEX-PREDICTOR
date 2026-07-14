import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexpredictor/models/college.dart';
import 'package:nexpredictor/services/college_filter_service.dart';
import 'package:nexpredictor/services/exam_config_service.dart';

void main() {
  group('CollegeFilterService Tests', () {
    final List<College> testColleges = [
      College(
        name: 'NIT Trichy',
        type: 'NIT',
        branch: 'Civil Engineering',
        state: 'Tamil Nadu',
        probability: 'HIGH',
        closingRank: 15000,
        avgPackage: 12.0,
        highestPackage: 20.0,
        placementRate: 85.0,
        seats: 50,
        roundRanks: [],
      ),
      College(
        name: 'IIIT Bangalore',
        type: 'IIIT',
        branch: 'Computer Science and Engineering',
        state: 'Karnataka',
        probability: 'HIGH',
        closingRank: 6000,
        avgPackage: 22.0,
        highestPackage: 45.0,
        placementRate: 98.0,
        seats: 120,
        roundRanks: [],
      ),
      College(
        name: 'IIT Bombay',
        type: 'IIT',
        branch: 'B.Tech + M.Tech Dual Degree in CSE',
        state: 'Maharashtra',
        probability: 'HIGH',
        closingRank: 500,
        avgPackage: 25.0,
        highestPackage: 60.0,
        placementRate: 99.0,
        seats: 30,
        roundRanks: [],
      ),
      College(
        name: 'KMC Mangalore',
        type: 'Private Medical',
        branch: 'MBBS Medicine',
        state: 'Karnataka',
        probability: 'HIGH',
        closingRank: 12000,
        avgPackage: 0.0,
        highestPackage: 0.0,
        placementRate: 0.0,
        seats: 150,
        roundRanks: [],
      ),
    ];

    test('getCollegeDegree correctly identifies degrees', () {
      expect(CollegeFilterService.getCollegeDegree(testColleges[0], 'JEE_MAIN'), 'B.Tech');
      expect(CollegeFilterService.getCollegeDegree(testColleges[1], 'JEE_MAIN'), 'B.Tech');
      expect(CollegeFilterService.getCollegeDegree(testColleges[2], 'JEE_ADVANCED'), 'B.Tech + M.Tech');
      expect(CollegeFilterService.getCollegeDegree(testColleges[3], 'NEET'), 'MBBS');
    });

    test('getCollegeDuration correctly identifies durations', () {
      expect(CollegeFilterService.getCollegeDuration(testColleges[0], 'JEE_MAIN'), '4 Years');
      expect(CollegeFilterService.getCollegeDuration(testColleges[1], 'JEE_MAIN'), '4 Years');
      expect(CollegeFilterService.getCollegeDuration(testColleges[2], 'JEE_ADVANCED'), '5 Years');
      expect(CollegeFilterService.getCollegeDuration(testColleges[3], 'NEET'), '5.5 Years');
    });

    test('filterColleges filters by degree and duration', () async {
      // Must load config to use StaticisService.matchesBranchFilter since it reads exam_configs
      WidgetsFlutterBinding.ensureInitialized();
      await ExamConfigService.loadConfigs();

      // Filter for B.Tech only
      final btechOnly = CollegeFilterService.filterColleges(
        examType: 'JEE_MAIN',
        allColleges: testColleges,
        searchQuery: '',
        selectedCollegeTypes: {},
        selectedBranches: {},
        selectedStates: {},
        selectedDurations: {},
        selectedDegrees: {'B.Tech'},
        packageRange: const RangeValues(0.0, 100.0),
        placementRange: const RangeValues(0.0, 100.0),
        sortBy: 'Closing Rank (Low to High)',
        hasPlacementStats: false,
      );
      expect(btechOnly.length, 2);
      expect(btechOnly.any((c) => c.name == 'IIIT Bangalore'), isTrue);
      expect(btechOnly.any((c) => c.name == 'NIT Trichy'), isTrue);

      // Filter for 5 Years duration only
      final fiveYearsOnly = CollegeFilterService.filterColleges(
        examType: 'JEE_ADVANCED',
        allColleges: testColleges,
        searchQuery: '',
        selectedCollegeTypes: {},
        selectedBranches: {},
        selectedStates: {},
        selectedDurations: {'5 Years'},
        selectedDegrees: {},
        packageRange: const RangeValues(0.0, 100.0),
        placementRange: const RangeValues(0.0, 100.0),
        sortBy: 'Closing Rank (Low to High)',
        hasPlacementStats: false,
      );
      expect(fiveYearsOnly.length, 1);
      expect(fiveYearsOnly.first.name, 'IIT Bombay');
    });
  });
}
