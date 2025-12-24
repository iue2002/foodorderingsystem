import 'package:flutter/material.dart';
import '../../theme.dart';

class FinancePage extends StatelessWidget {
  const FinancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('财务管理'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppTheme.background,
      body: Center(
        child: Text(
          '财务数据与导出功能待实现',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      ),
    );
  }
}
