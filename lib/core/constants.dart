import 'package:flutter/material.dart';

/// App-wide constants.
class AppConstants {
  AppConstants._();

  /// Application name displayed in the UI.
  static const String appName = 'Suara Nabawiy';

  /// Current program title (placeholder — will be dynamic later).
  static const String programTitle = 'Kajian Pagi - Adab Islami';

  /// Current program speaker.
  static const String programSpeaker = 'Bersama Ustadz Abdul Aziz';

  /// Radio stream URL.
  static const String streamUrl =
      'https://n0a.radiojar.com/4ywdgup3bnzuv?rj-ttl=5&rj-tok=AAABnZkCr3QALpGPr1jZU3WFTA';
}

/// App-wide color palette — Dark theme with Gold accents.
class AppColors {
  AppColors._();

  // Background
  static const Color backgroundDark = Color(0xFF1A1210);
  static const Color backgroundMid = Color(0xFF2A1F18);
  static const Color backgroundWarm = Color(0xFF3D2E22);
  static const Color backgroundAmber = Color(0xFF5C4330);

  // Gold / Amber accents
  static const Color gold = Color(0xFFD4A44A);
  static const Color goldLight = Color(0xFFE8C87A);
  static const Color goldDark = Color(0xFFB8892E);
  static const Color amber = Color(0xFFC49A3C);

  // Text colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color white90 = Color(0xE6FFFFFF);
  static const Color white70 = Color(0xB3FFFFFF);
  static const Color white50 = Color(0x80FFFFFF);
  static const Color white30 = Color(0x4DFFFFFF);
  static const Color white10 = Color(0x1AFFFFFF);

  // Status
  static const Color liveGreen = Color(0xFF4CAF50);

  // UI Surface
  static const Color surface = Color(0xFF2C2220);
  static const Color surfaceLight = Color(0xFF3A2E28);
  static const Color divider = Color(0x33FFFFFF);

  /// Main background gradient.
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundDark, backgroundMid, backgroundWarm, backgroundAmber, backgroundMid, backgroundDark],
    stops: [0.0, 0.2, 0.4, 0.55, 0.75, 1.0],
  );
}

/// App-wide text styles.
class AppTextStyles {
  AppTextStyles._();

  static const TextStyle appBarTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
    letterSpacing: 0.5,
  );

  static const TextStyle liveLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.white70,
    letterSpacing: 2.0,
  );

  static const TextStyle programTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
    height: 1.3,
  );

  static const TextStyle programSpeaker = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.white50,
  );

  static const TextStyle timeLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.white30,
    letterSpacing: 1.0,
  );

  static const TextStyle statusText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.white70,
  );

  static const TextStyle errorText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.gold,
  );

  static const TextStyle navLabel = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );
}
