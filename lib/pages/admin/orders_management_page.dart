import 'package:flutter/material.dart';
import '../../theme.dart';

class OrdersManagementPage extends StatelessWidget {
  const OrdersManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('订单管理'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppTheme.background,
      body: Center(
        child: Text(
          '订单管理功能待实现',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      ),
    );
  }
}
