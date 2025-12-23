import 'package:flutter/cupertino.dart';

class AppTheme {
  static const Color primary = Color(0xFF007AFF); // iOS blue
  static const Color background = Color(0xFFF2F2F7);

  static final CupertinoThemeData cupertino = CupertinoThemeData(
    primaryColor: primary,
    scaffoldBackgroundColor: background,
    barBackgroundColor: CupertinoColors.systemBackground,
    textTheme: CupertinoTextThemeData(
      textStyle: TextStyle(
        fontFamily: '.SF Pro Text',
        color: CupertinoColors.label,
        fontSize: 16,
      ),
      navLargeTitleTextStyle: TextStyle(
        fontFamily: '.SF Pro Text',
        fontSize: 28,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
