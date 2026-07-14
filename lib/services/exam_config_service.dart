import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class DefaultFilters {
  final List<String> collegeTypes;
  final List<String> durations;
  final List<String> degrees;
  final List<String> branches;
  final List<String> states;

  const DefaultFilters({
    required this.collegeTypes,
    required this.durations,
    required this.degrees,
    required this.branches,
    required this.states,
  });

  factory DefaultFilters.fromJson(Map<String, dynamic> json) {
    return DefaultFilters(
      collegeTypes: List<String>.from(json['collegeTypes'] ?? []),
      durations: List<String>.from(json['durations'] ?? []),
      degrees: List<String>.from(json['degrees'] ?? []),
      branches: List<String>.from(json['branches'] ?? []),
      states: List<String>.from(json['states'] ?? []),
    );
  }
}

class ExamConfig {
  final String examType;
  final String titleSuffix;
  final List<String> collegeTypes;
  final List<String> degrees;
  final List<String> branches;
  final List<String> states;
  final List<String> durations;
  final bool hasPlacementStats;
  final String defaultDomicileState;
  final int probabilityHighThreshold;
  final int probabilityMediumThreshold;
  final Map<String, List<String>> branchMappings;
  final DefaultFilters defaultFilters;

  const ExamConfig({
    required this.examType,
    required this.titleSuffix,
    required this.collegeTypes,
    required this.degrees,
    required this.branches,
    required this.states,
    required this.durations,
    required this.defaultDomicileState,
    required this.probabilityHighThreshold,
    required this.probabilityMediumThreshold,
    required this.branchMappings,
    required this.defaultFilters,
    this.hasPlacementStats = true,
  });

  factory ExamConfig.fromJson(Map<String, dynamic> json) {
    final rawMappings = json['branchMappings'] as Map<String, dynamic>? ?? {};
    final branchMappings = rawMappings.map(
      (k, v) => MapEntry(k, List<String>.from(v)),
    );

    return ExamConfig(
      examType: json['examType'] as String,
      titleSuffix: json['titleSuffix'] as String? ?? '',
      collegeTypes: List<String>.from(json['collegeTypes'] ?? []),
      degrees: List<String>.from(json['degrees'] ?? []),
      branches: List<String>.from(json['branches'] ?? []),
      states: List<String>.from(json['states'] ?? []),
      durations: List<String>.from(json['durations'] ?? []),
      defaultDomicileState: json['defaultDomicileState'] as String? ?? 'Karnataka',
      probabilityHighThreshold: json['probabilityHighThreshold'] as int? ?? 1000,
      probabilityMediumThreshold: json['probabilityMediumThreshold'] as int? ?? -500,
      branchMappings: branchMappings,
      defaultFilters: DefaultFilters.fromJson(json['defaultFilters'] ?? {}),
      hasPlacementStats: json['hasPlacementStats'] as bool? ?? true,
    );
  }
}

class ExamConfigService {
  static Map<String, ExamConfig> _configs = {};

  static final ExamConfig _defaultConfig = ExamConfig(
    examType: 'DEFAULT',
    titleSuffix: '',
    collegeTypes: const ['Others'],
    degrees: const ['B.Tech'],
    branches: const ['Computer Science & Allied Branches'],
    states: const ['Karnataka'],
    durations: const ['4 Years'],
    defaultDomicileState: 'Karnataka',
    probabilityHighThreshold: 1000,
    probabilityMediumThreshold: -500,
    branchMappings: const {},
    defaultFilters: const DefaultFilters(
      collegeTypes: [],
      durations: [],
      degrees: [],
      branches: [],
      states: [],
    ),
    hasPlacementStats: true,
  );

  static Future<void> loadConfigs() async {
    if (_configs.isNotEmpty) return;
    try {
      final jsonString = await rootBundle.loadString('assets/data/exam_configs.json');
      final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
      _configs = jsonMap.map(
        (key, value) => MapEntry(key, ExamConfig.fromJson(value as Map<String, dynamic>)),
      );
    } catch (e) {
      debugPrint('Error loading exam configs: $e');
    }
  }

  static ExamConfig getConfig(String examType) {
    return _configs[examType] ?? _defaultConfig;
  }
}
