import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    double logoWidth;

    if (width >= 1024) {
      // Desktop
      logoWidth = 145;
    } else if (width >= 768) {
      // Tablet
      logoWidth = 120;
    } else {
      // Mobile
      logoWidth = 100;
    }

    return Image.asset(
      'assets/data/images/logo.png',
      width: logoWidth,
      fit: BoxFit.contain,
    );
  }
}
