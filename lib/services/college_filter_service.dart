import 'package:flutter/material.dart';
import '../models/college.dart';
import './staticis_service.dart';

class CollegeFilterService {
  static String getCollegeDegree(College college, String examType) {
    final branchLower = college.branch.toLowerCase();
    
    if (branchLower.contains('mbbs') || branchLower.contains('medicine')) {
      return 'MBBS';
    }
    if (branchLower.contains('bds') || branchLower.contains('dental')) {
      return 'BDS';
    }
    if (branchLower.contains('bams') || branchLower.contains('ayurveda')) {
      return 'BAMS';
    }
    if (branchLower.contains('bhms') || branchLower.contains('homeopathy')) {
      return 'BHMS';
    }
    if (branchLower.contains('pharmacy') || branchLower.contains('b.pharm') || branchLower.contains('b.pharmacy')) {
      if (examType == 'EAMCET') {
        return 'B.Pharmacy';
      }
      return 'B.Pharm';
    }
    if (branchLower.contains('agriculture') || branchLower.contains('agri')) {
      return 'B.Sc Agriculture';
    }
    if (branchLower.contains('architecture') || branchLower.contains('b.arch')) {
      return 'B.Arch';
    }
    if (branchLower.contains('b.des') || branchLower.contains('design')) {
      return 'B.Des';
    }
    if (branchLower.contains('dual degree') || branchLower.contains('integrated')) {
      if (branchLower.contains('m.tech') || branchLower.contains('master of technology')) {
        return 'B.Tech + M.Tech';
      }
      if (branchLower.contains('mba') || branchLower.contains('master of business')) {
        return 'B.Tech + MBA';
      }
      if (branchLower.contains('m.sc') || branchLower.contains('master of science')) {
        return 'B.Sc + M.Sc';
      }
    }
    
    if (examType == 'KCET' || examType == 'COMEDK') {
      return 'B.E';
    }
    return 'B.Tech';
  }

  static String getCollegeDuration(College college, String examType) {
    final degree = getCollegeDegree(college, examType);
    
    if (degree == 'MBBS') {
      return '5.5 Years';
    }
    if (degree == 'B.Arch') {
      return '5 Years';
    }
    if (degree == 'B.Tech + M.Tech' || degree == 'B.Tech + MBA' || degree == 'B.Sc + M.Sc') {
      return '5 Years';
    }
    
    return '4 Years';
  }

  static List<College> filterColleges({
    required String examType,
    required List<College> allColleges,
    required String searchQuery,
    required Set<String> selectedCollegeTypes,
    required Set<String> selectedBranches,
    required Set<String> selectedStates,
    required Set<String> selectedDurations,
    required Set<String> selectedDegrees,
    required RangeValues packageRange,
    required RangeValues placementRange,
    required String sortBy,
    required bool hasPlacementStats,
  }) {
    return allColleges.where((college) {
      if (searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        if (!college.name.toLowerCase().contains(query) &&
            !college.branch.toLowerCase().contains(query)) {
          return false;
        }
      }

      if (selectedCollegeTypes.isNotEmpty && !selectedCollegeTypes.contains(college.type)) {
        return false;
      }

      if (!StaticisService.matchesBranchFilter(examType, college.branch, selectedBranches)) {
        return false;
      }

      if (selectedStates.isNotEmpty) {
        if (selectedStates.contains('Near My State')) {
          final nearStates = {'Karnataka', 'Kerala', 'Tamil Nadu', 'Telangana'};
          if (!nearStates.contains(college.state) && !selectedStates.contains(college.state)) {
            return false;
          }
        } else {
          if (!selectedStates.contains(college.state)) {
            return false;
          }
        }
      }

      if (selectedDegrees.isNotEmpty) {
        final degree = getCollegeDegree(college, examType);
        if (!selectedDegrees.contains(degree)) {
          return false;
        }
      }

      if (selectedDurations.isNotEmpty) {
        final duration = getCollegeDuration(college, examType);
        if (!selectedDurations.contains(duration)) {
          return false;
        }
      }

      if (hasPlacementStats) {
        if (college.avgPackage < packageRange.start || college.avgPackage > packageRange.end) {
          return false;
        }
        if (college.placementRate < placementRange.start || college.placementRate > placementRange.end) {
          return false;
        }
      }

      return true;
    }).toList()
      ..sort((a, b) {
        if (sortBy == 'Closing Rank (Low to High)') {
          return a.closingRank.compareTo(b.closingRank);
        } else if (sortBy == 'Closing Rank (High to Low)') {
          return b.closingRank.compareTo(a.closingRank);
        } else if (sortBy == 'Average Package (High to Low)') {
          return b.avgPackage.compareTo(a.avgPackage);
        } else {
          return a.name.compareTo(b.name);
        }
      });
  }
}
