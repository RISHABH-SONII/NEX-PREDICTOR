import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/exam_type.dart';
import '../models/gender.dart';
import './exam_config_service.dart';

class ExamService {
  Future<List<ExamType>> getExamTypes() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/data/exam_types.json',
      );

      final List<dynamic> jsonList =
          jsonDecode(jsonString);

      return jsonList
          .map(
            (item) => ExamType.fromJson(item),
          )
          .toList();
    } catch (e) {
      throw Exception(
        'Failed to load exam types: $e',
      );
    }
  }

  String getCategoryName({
    required String examType,
    required String? categoryCode,
    required List<ExamType> examTypes,
  }) {
    if (categoryCode == null) return 'General';
    if (examTypes.isEmpty) return categoryCode;

    try {
      final exam = examTypes.firstWhere((e) => e.code == examType);
      final category = exam.categories.firstWhere((c) => c.code == categoryCode);
      return category.name;
    } catch (_) {
      return categoryCode;
    }
  }

  String getDomicileState(String examCode) {
    return ExamConfigService.getConfig(examCode).defaultDomicileState;
  }

  String getGenderName(Gender? gender) {
    if (gender == null) return 'Male';
    switch (gender) {
      case Gender.male:
        return 'Male';
      case Gender.female:
        return 'Female';
    }
  }
}