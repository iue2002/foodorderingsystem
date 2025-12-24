import 'package:flutter/material.dart';
import '../../theme.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('数据分析'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppTheme.background,
      body: Center(
        child: Text(
          '数据分析仪表盘待实现',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      ),
    );
  }
}
