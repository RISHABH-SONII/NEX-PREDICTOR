import 'package:flutter/material.dart';

import '../services/prediction_session_service.dart';

class StartupRouterScreen extends StatefulWidget {
  const StartupRouterScreen({super.key});

  @override
  State<StartupRouterScreen> createState() => _StartupRouterScreenState();
}

class _StartupRouterScreenState extends State<StartupRouterScreen> {
  final PredictionSessionService _sessionService = PredictionSessionService();

  @override
  void initState() {
    super.initState();
    _routeUser();
  }

  Future<void> _routeUser() async {
    debugPrint('Loading session...');
    await _sessionService.loadFromCache();
    debugPrint('Has Session = ${_sessionService.hasSession}');

    if (!mounted) {
      return;
    }

    if (_sessionService.hasSession) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      Navigator.pushReplacementNamed(context, '/preferences');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
