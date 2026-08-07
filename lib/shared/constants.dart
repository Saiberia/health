import 'package:flutter/material.dart';

/// Shared constants for HealthPulse app
class AppConstants {
  // Color scheme
  static const Color primaryColor = Colors.blue;
  static const Color sleepColor = Colors.indigo;
  static const Color recoveryColor = Colors.green;
  static const Color hrvColor = Colors.orange;
  static const Color hrColor = Colors.red;
  static const Color stepsColor = Colors.blue;
  static const Color caloriesColor = Colors.orange;
  
  // Algorithm thresholds
  static const int optimalSleepMinMinutes = 420; // 7 hours
  static const int optimalSleepMaxMinutes = 540; // 9 hours
  static const double optimalSleepEfficiency = 85.0;
  static const double optimalDeepSleepPercent = 20.0; // middle of 15-25%
  static const double optimalRemSleepPercent = 22.5; // middle of 20-25%
  
  // HRV baseline window (days)
  static const int hrvBaselineDays = 30;
  
  // Strain scale
  static const double maxStrain = 21.0;
  
  // Steps goal default
  static const int defaultStepsGoal = 10000;
  
  // Sync
  static const String syncServiceType = '_healthpulse._tcp.';
  static const String syncApiVersion = 'v1';
}

/// Shared widget extensions
extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => mediaQuery.size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
}
