import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:nexpredictor/models/college.dart';


class CollegeService {
  static const String _assetPath =
      'assets/data/colleges.json';

  Future<List<College>> getAllColleges() async {
    final jsonString =
        await rootBundle.loadString(_assetPath);

    final List<dynamic> json =
        jsonDecode(jsonString);

    return json
        .map(
          (item) => College.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}