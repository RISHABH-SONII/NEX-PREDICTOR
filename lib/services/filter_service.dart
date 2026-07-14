import 'package:flutter/material.dart';

class CollegeTypeFilterService {
  final Map<String, Set<String>> _selections = {};

  Set<String> get(String examType) {
    return _selections[examType] ??= {};
  }

  void set(String examType, Set<String> value) {
    _selections[examType] = Set.from(value);
  }

  void clear(String examType) {
    _selections[examType]?.clear();
  }
}

class CourseDurationFilterService {
  final Map<String, Set<String>> _selections = {};

  Set<String> get(String examType) {
    return _selections[examType] ??= {};
  }

  void set(String examType, Set<String> value) {
    _selections[examType] = Set.from(value);
  }

  void clear(String examType) {
    _selections[examType]?.clear();
  }
}

class DegreeFilterService {
  final Map<String, Set<String>> _selections = {};

  Set<String> get(String examType) {
    return _selections[examType] ??= {};
  }

  void set(String examType, Set<String> value) {
    _selections[examType] = Set.from(value);
  }

  void clear(String examType) {
    _selections[examType]?.clear();
  }
}

class BranchFilterService {
  final Map<String, Set<String>> _selections = {};

  Set<String> get(String examType) {
    return _selections[examType] ??= {};
  }

  void set(String examType, Set<String> value) {
    _selections[examType] = Set.from(value);
  }

  void clear(String examType) {
    _selections[examType]?.clear();
  }
}

class StateFilterService {
  final Map<String, Set<String>> _selections = {};

  Set<String> get(String examType) {
    return _selections[examType] ??= {};
  }

  void set(String examType, Set<String> value) {
    _selections[examType] = Set.from(value);
  }

  void clear(String examType) {
    _selections[examType]?.clear();
  }
}

class PlacementFilterService {
  final Map<String, RangeValues> _ranges = {};

  RangeValues get(String examType) {
    return _ranges[examType] ??= const RangeValues(0.0, 100.0);
  }

  void set(String examType, RangeValues value) {
    _ranges[examType] = value;
  }

  void clear(String examType) {
    _ranges[examType] = const RangeValues(0.0, 100.0);
  }
}

class PackageFilterService {
  final Map<String, RangeValues> _ranges = {};

  RangeValues get(String examType) {
    return _ranges[examType] ??= const RangeValues(0.0, 50.0);
  }

  void set(String examType, RangeValues value) {
    _ranges[examType] = value;
  }

  void clear(String examType) {
    _ranges[examType] = const RangeValues(0.0, 50.0);
  }
}

class SearchFilterService {
  final Map<String, String> _queries = {};

  String get(String examType) {
    return _queries[examType] ?? '';
  }

  void set(String examType, String value) {
    _queries[examType] = value;
  }

  void clear(String examType) {
    _queries[examType] = '';
  }
}
