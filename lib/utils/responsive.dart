import 'package:flutter/material.dart';

class ResponsiveUtils {
  // 屏幕断点
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1440;

  // 获取屏幕类型
  static ScreenType getScreenType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width < mobileBreakpoint) {
      return ScreenType.mobile;
    } else if (width < tabletBreakpoint) {
      return ScreenType.tablet;
    } else if (width < desktopBreakpoint) {
      return ScreenType.desktop;
    } else {
      return ScreenType.largeDesktop;
    }
  }

  // 检查是否为移动端
  static bool isMobile(BuildContext context) {
    return getScreenType(context) == ScreenType.mobile;
  }

  // 检查是否为平板端
  static bool isTablet(BuildContext context) {
    return getScreenType(context) == ScreenType.tablet;
  }

  // 检查是否为桌面端
  static bool isDesktop(BuildContext context) {
    final type = getScreenType(context);
    return type == ScreenType.desktop || type == ScreenType.largeDesktop;
  }

  // 获取响应式值
  static T getValue<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
    T? largeDesktop,
  }) {
    final type = getScreenType(context);

    switch (type) {
      case ScreenType.mobile:
        return mobile;
      case ScreenType.tablet:
        return tablet ?? mobile;
      case ScreenType.desktop:
        return desktop ?? tablet ?? mobile;
      case ScreenType.largeDesktop:
        return largeDesktop ?? desktop ?? tablet ?? mobile;
    }
  }

  // 获取响应式内边距
  static EdgeInsets getPadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
    } else if (isTablet(context)) {
      return const EdgeInsets.symmetric(horizontal: 24, vertical: 12);
    } else {
      return const EdgeInsets.symmetric(horizontal: 32, vertical: 16);
    }
  }

  // 获取响应式卡片间距
  static double getCardSpacing(BuildContext context) {
    if (isMobile(context)) {
      return 12;
    } else if (isTablet(context)) {
      return 16;
    } else {
      return 20;
    }
  }

  // 获取网格列数
  static int getGridColumns(BuildContext context) {
    if (isMobile(context)) {
      return 2;
    } else if (isTablet(context)) {
      return 3;
    } else {
      return 4;
    }
  }

  // 获取商品网格列数
  static int getProductGridColumns(BuildContext context) {
    final type = getScreenType(context);
    switch (type) {
      case ScreenType.mobile:
        return 2;
      case ScreenType.tablet:
        return 3;
      case ScreenType.desktop:
        return 4;
      case ScreenType.largeDesktop:
        return 5;
    }
  }

  // 获取响应式字体大小
  static double getFontSize(BuildContext context, double mobileSize) {
    if (isMobile(context)) {
      return mobileSize;
    } else if (isTablet(context)) {
      return mobileSize * 1.1;
    } else {
      return mobileSize * 1.2;
    }
  }

  // 获取响应式图标大小
  static double getIconSize(BuildContext context, double mobileSize) {
    if (isMobile(context)) {
      return mobileSize;
    } else if (isTablet(context)) {
      return mobileSize * 1.2;
    } else {
      return mobileSize * 1.4;
    }
  }

  // 获取响应式按钮高度
  static double getButtonHeight(BuildContext context) {
    if (isMobile(context)) {
      return 44;
    } else if (isTablet(context)) {
      return 48;
    } else {
      return 52;
    }
  }

  // 获取侧边栏宽度
  static double getSidebarWidth(BuildContext context) {
    final type = getScreenType(context);
    switch (type) {
      case ScreenType.mobile:
        return 0; // 移动端不使用侧边栏
      case ScreenType.tablet:
        return 200;
      case ScreenType.desktop:
        return 240;
      case ScreenType.largeDesktop:
        return 280;
    }
  }

  // 获取内容区域最大宽度
  static double getContentMaxWidth(BuildContext context) {
    final type = getScreenType(context);
    switch (type) {
      case ScreenType.mobile:
        return double.infinity;
      case ScreenType.tablet:
        return 768;
      case ScreenType.desktop:
        return 1024;
      case ScreenType.largeDesktop:
        return 1200;
    }
  }

  // 获取卡片高度
  static double getCardHeight(BuildContext context) {
    if (isMobile(context)) {
      return 200;
    } else if (isTablet(context)) {
      return 240;
    } else {
      return 280;
    }
  }

  // 获取图片高度
  static double getImageHeight(BuildContext context, {bool isBanner = false}) {
    final type = getScreenType(context);

    if (isBanner) {
      switch (type) {
        case ScreenType.mobile:
          return 180;
        case ScreenType.tablet:
          return 220;
        case ScreenType.desktop:
          return 260;
        case ScreenType.largeDesktop:
          return 300;
      }
    } else {
      switch (type) {
        case ScreenType.mobile:
          return 120;
        case ScreenType.tablet:
          return 140;
        case ScreenType.desktop:
          return 160;
        case ScreenType.largeDesktop:
          return 180;
      }
    }
  }
}

enum ScreenType {
  mobile,
  tablet,
  desktop,
  largeDesktop,
}

// 响应式布局组件
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  final Widget? largeDesktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.largeDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final type = ResponsiveUtils.getScreenType(context);

    switch (type) {
      case ScreenType.mobile:
        return mobile;
      case ScreenType.tablet:
        return tablet ?? mobile;
      case ScreenType.desktop:
        return desktop ?? tablet ?? mobile;
      case ScreenType.largeDesktop:
        return largeDesktop ?? desktop ?? tablet ?? mobile;
    }
  }
}

// 响应式网格组件
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final int? mobileColumns;
  final int? tabletColumns;
  final int? desktopColumns;
  final int? largeDesktopColumns;
  final double spacing;
  final double runSpacing;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.mobileColumns,
    this.tabletColumns,
    this.desktopColumns,
    this.largeDesktopColumns,
    this.spacing = 12.0,
    this.runSpacing = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    final type = ResponsiveUtils.getScreenType(context);

    final int columns = () {
      switch (type) {
        case ScreenType.mobile:
          return mobileColumns ?? 2;
        case ScreenType.tablet:
          return tabletColumns ?? 3;
        case ScreenType.desktop:
          return desktopColumns ?? 4;
        case ScreenType.largeDesktop:
          return largeDesktopColumns ?? 5;
      }
    }();

    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: spacing,
      mainAxisSpacing: runSpacing,
      children: children,
    );
  }
}