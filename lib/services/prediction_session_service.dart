import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/prediction_session.dart';

class PredictionSessionService extends ChangeNotifier {
  static const String cacheKey = 'active_prediction_session';

  PredictionSession? _session;

  PredictionSession? get session => _session;

  bool get hasSession => _session != null;

  Future<void> saveSession(PredictionSession session) async {
    _session = session;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(cacheKey, jsonEncode(session.toJson()));

    debugPrint('Session Saved Successfully');

    notifyListeners();
  }

  Future<void> loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();

    final cached = prefs.getString(cacheKey);

    debugPrint('Cached Value = $cached');

    if (cached == null) {
      return;
    }

    final json = jsonDecode(cached);

    _session = PredictionSession.fromJson(json);

    notifyListeners();
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(cacheKey);

    _session = null;

    notifyListeners();
  }
}
