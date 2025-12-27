import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

// 全局无动画跳转，用于避免与自定义切换动画冲突
class NoTransitionsBuilder extends PageTransitionsBuilder {
  const NoTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}

class AppTheme {
  // 美团风格主色调
  static const Color primaryOrange = Color(0xFFFF6200);
  static const Color lightOrange = Color(0xFFFF8A5C);
  static const Color darkOrange = Color(0xFFE55100);

  // 辅助色
  static const Color successGreen = Color(0xFF52C41A);
  static const Color errorRed = Color(0xFFFF4D4F);
  static const Color warningYellow = Color(0xFFFAAD14);
  static const Color infoBlue = Color(0xFF1890FF);

  // 中性色
  static const Color textPrimary = Color(0xFF262626);
  static const Color textSecondary = Color(0xFF8C8C8C);
  static const Color textDisabled = Color(0xFFBFBFBF);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE8E8E8);
  static const Color borderLight = Color(0xFFF2F2F2);

  // 边距圆角常量
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 6.0;
  static const double radiusLarge = 10.0;
  static const double radiusXLarge = 14.0;

  // 间距常量
  static const double spacingXSmall = 3.0;
  static const double spacingSmall = 7.0;
  static const double spacingMedium = 10.0;
  static const double spacingLarge = 14.0;
  static const double spacingXLarge = 17.0;
  static const double spacingXXLarge = 20.0;

  // 字号常量
  static const double fontSizeCaption = 9.0;
  static const double fontSizeSmall = 10.0;
  static const double fontSizeMedium = 12.0;
  static const double fontSizeNormal = 14.0;
  static const double fontSizeLarge = 15.0;
  static const double fontSizeXLarge = 17.0;
  static const double fontSizeXXLarge = 19.0;
  static const double fontSizeXXXLarge = 20.0;

  // Material Design 主题
  static ThemeData get material {
    return ThemeData(
      useMaterial3: true,
      // 强制使用亮色主题，禁用深色模式
      brightness: Brightness.light,
      // 禁用系统深色模式自动适配
      platform: TargetPlatform.android,
      // 页面切换动画：默认关闭全局动画，使用局部自定义切换（如 AdminMainLayout 的滑动）
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: NoTransitionsBuilder(),
          TargetPlatform.iOS: NoTransitionsBuilder(),
          TargetPlatform.windows: NoTransitionsBuilder(),
          TargetPlatform.macOS: NoTransitionsBuilder(),
          TargetPlatform.linux: NoTransitionsBuilder(),
        },
      ),

      // 色彩方案
      colorScheme: const ColorScheme.light(
        primary: primaryOrange,
        secondary: lightOrange,
        surface: surface,
        background: background,
        error: errorRed,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimary,
        onBackground: textPrimary,
        onError: Colors.white,
      ),

      // AppBar 主题
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: border,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: fontSizeLarge,
          fontWeight: FontWeight.w600,
        ),
      ),

      // 按钮主题
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: spacingXXLarge,
            vertical: spacingMedium,
          ),
          textStyle: const TextStyle(
            fontSize: fontSizeNormal,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryOrange,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: spacingLarge,
            vertical: spacingSmall,
          ),
          textStyle: const TextStyle(
            fontSize: fontSizeMedium,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryOrange,
          side: const BorderSide(color: primaryOrange, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: spacingXXLarge,
            vertical: spacingMedium,
          ),
          textStyle: const TextStyle(
            fontSize: fontSizeNormal,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      // 输入框主题
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: primaryOrange, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: errorRed),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spacingLarge,
          vertical: spacingMedium,
        ),
        hintStyle: const TextStyle(
          color: textSecondary,
          fontSize: fontSizeMedium,
        ),
        labelStyle: const TextStyle(
          color: textSecondary,
          fontSize: fontSizeMedium,
        ),
      ),

      // 底部导航栏主题
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primaryOrange,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: TextStyle(
          fontSize: fontSizeSmall,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: TextStyle(fontSize: fontSizeSmall),
      ),

      // 文本主题
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: textPrimary,
          fontSize: 32.0,
          fontWeight: FontWeight.bold,
        ),
        displayMedium: TextStyle(
          color: textPrimary,
          fontSize: 28.0,
          fontWeight: FontWeight.bold,
        ),
        displaySmall: TextStyle(
          color: textPrimary,
          fontSize: 24.0,
          fontWeight: FontWeight.bold,
        ),
        headlineLarge: TextStyle(
          color: textPrimary,
          fontSize: 22.0,
          fontWeight: FontWeight.w600,
        ),
        headlineMedium: TextStyle(
          color: textPrimary,
          fontSize: 20.0,
          fontWeight: FontWeight.w600,
        ),
        headlineSmall: TextStyle(
          color: textPrimary,
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontSize: 16.0,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: textPrimary,
          fontSize: 14.0,
          fontWeight: FontWeight.w500,
        ),
        titleSmall: TextStyle(
          color: textPrimary,
          fontSize: 12.0,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(color: textPrimary, fontSize: 16.0),
        bodyMedium: TextStyle(color: textPrimary, fontSize: 14.0),
        bodySmall: TextStyle(color: textSecondary, fontSize: 12.0),
        labelLarge: TextStyle(
          color: textPrimary,
          fontSize: 14.0,
          fontWeight: FontWeight.w500,
        ),
        labelMedium: TextStyle(
          color: textSecondary,
          fontSize: 12.0,
          fontWeight: FontWeight.w500,
        ),
        labelSmall: TextStyle(
          color: textDisabled,
          fontSize: 10.0,
          fontWeight: FontWeight.w500,
        ),
      ),

      // 分割线主题
      dividerTheme: const DividerThemeData(
        color: border,
        thickness: 1,
        space: 0,
      ),
    );
  }

  // Cupertino 主题
  static CupertinoThemeData get cupertino => CupertinoThemeData(
    primaryColor: primaryOrange,
    primaryContrastingColor: Colors.white,
    brightness: Brightness.light,
    scaffoldBackgroundColor: background,
    barBackgroundColor: surface,
    textTheme: CupertinoTextThemeData(
      primaryColor: textPrimary,
      textStyle: const TextStyle(fontSize: 16.0, color: textPrimary),
      navTitleTextStyle: const TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      navLargeTitleTextStyle: const TextStyle(
        fontSize: 34.0,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      pickerTextStyle: const TextStyle(fontSize: 20.0, color: textPrimary),
    ),
  );

  // 卡片阴影
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  // 按钮阴影
  static List<BoxShadow> get buttonShadow => [
    BoxShadow(
      color: primaryOrange.withOpacity(0.3),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];
}
