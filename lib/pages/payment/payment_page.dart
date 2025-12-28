import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme.dart';
import '../../services/api.dart';
import '../../providers/auth_provider.dart';
import '../../models/order_model.dart';

class PaymentPage extends StatefulWidget {
  final int orderId;
  const PaymentPage({super.key, required this.orderId});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  OrderModel? _order;
  bool _loading = true;
  String _selectedPaymentMethod = 'wechat';

  @override
  void initState() {
    super.initState();
    _loadOrderDetail();
  }

  Future<void> _loadOrderDetail() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final resp = await ApiService.getOrderDetail(widget.orderId);
      if (resp.data['ok'] == true && mounted) {
        final orderData = resp.data['order'];
        setState(() {
          _order = OrderModel.fromJson(orderData);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载订单失败: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  Future<void> _payOrder() async {
    try {
      final resp = await ApiService.payOrder(widget.orderId);
      if (resp.data['ok'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('支付成功！'), backgroundColor: AppTheme.successGreen),
        );
        Navigator.pop(context, true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('支付失败'), backgroundColor: AppTheme.errorRed),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('支付失败: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _order == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('订单支付'),
          backgroundColor: AppTheme.surface,
          foregroundColor: AppTheme.textPrimary,
          elevation: 0,
        ),
        backgroundColor: AppTheme.background,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('订单支付'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppTheme.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 订单信息卡片
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.store, size: 20, color: AppTheme.textSecondary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _order!.items.isNotEmpty
                                ? (_order!.items[0].dish?.shopName ?? '未知店铺')
                                : '未知店铺',
                            style: const TextStyle(
                              fontSize: AppTheme.fontSizeMedium,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // 订单商品
                    ..._order!.items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.border),
                              ),
                              child: item.dish != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        item.dish!.displayImage,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: AppTheme.background,
                                            child: const Icon(Icons.restaurant, color: AppTheme.textDisabled),
                                          );
                                        },
                                      ),
                                    )
                                  : Container(
                                      color: AppTheme.background,
                                      child: const Icon(Icons.restaurant, color: AppTheme.textDisabled),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.dish?.name ?? '未知菜品',
                                    style: const TextStyle(
                                      fontSize: AppTheme.fontSizeMedium,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '¥${item.price ?? '0.00'} × ${item.quantity}',
                                    style: const TextStyle(
                                      fontSize: AppTheme.fontSizeSmall,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    const Divider(),
                    const SizedBox(height: 12),
                    // 订单金额
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('订单金额：', style: TextStyle(fontSize: AppTheme.fontSizeMedium)),
                        Text(
                          _order!.formattedTotalPrice,
                          style: const TextStyle(
                            fontSize: AppTheme.fontSizeXLarge,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryOrange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 支付方式卡片
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '选择支付方式',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeMedium,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption('wechat', '微信支付', Icons.payment_outlined),
                    const SizedBox(height: 8),
                    _buildPaymentOption('alipay', '支付宝', Icons.account_balance_wallet_outlined),
                    const SizedBox(height: 8),
                    _buildPaymentOption('cash', '现金支付', Icons.money_outlined),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // 支付按钮
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _payOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text(
                  '确认支付',
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeLarge,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(String value, String label, IconData icon) {
    return InkWell(
      onTap: () {
        setState(() => _selectedPaymentMethod = value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _selectedPaymentMethod == value
              ? AppTheme.primaryOrange.withOpacity(0.1)
              : AppTheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _selectedPaymentMethod == value ? AppTheme.primaryOrange : AppTheme.border,
            width: _selectedPaymentMethod == value ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: _selectedPaymentMethod == value ? AppTheme.primaryOrange : AppTheme.textSecondary),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: AppTheme.fontSizeMedium,
                color: _selectedPaymentMethod == value ? AppTheme.primaryOrange : AppTheme.textPrimary,
                fontWeight: _selectedPaymentMethod == value ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (_selectedPaymentMethod == value)
              const Spacer(),
              const Icon(Icons.check_circle, color: AppTheme.primaryOrange),
            ],
        ),
      ),
    );
  }
}
