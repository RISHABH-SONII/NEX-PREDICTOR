import 'exam_config_service.dart';

class StaticisService {
  static String getProbability(String examType, int userRank, int closingRank) {
    final diff = closingRank - userRank;
    final config = ExamConfigService.getConfig(examType);

    if (diff > config.probabilityHighThreshold) {
      return 'HIGH';
    } else if (diff >= config.probabilityMediumThreshold) {
      return 'MEDIUM';
    } else {
      return 'LOW';
    }
  }

  static bool matchesBranchFilter(String examType, String branch, Set<String> selectedBranches) {
    if (selectedBranches.isEmpty) return true;
    final lower = branch.toLowerCase();

    final config = ExamConfigService.getConfig(examType);
    final mappings = config.branchMappings;

    for (final selected in selectedBranches) {
      final keywords = mappings[selected];
      if (keywords != null && keywords.isNotEmpty) {
        final matches = keywords.any((k) => lower.contains(k.toLowerCase()));
        if (matches) return true;
      } else {
        if (lower.contains(selected.toLowerCase())) return true;
      }
    }

    return false;
  }
}
