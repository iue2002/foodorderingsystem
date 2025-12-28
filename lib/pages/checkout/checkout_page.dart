import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme.dart';
import '../../services/api.dart';
import '../../models/dish_model.dart';
import '../../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  int? _dishId;
  int _quantity = 1;
  DishModel? _dish;
  bool _loading = true;
  final _noteController = TextEditingController();
  String _selectedPaymentMethod = 'wechat';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    // 确保在首帧之后再读取 GoRouter 的 context，避免在构建前访问导致异常
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDish());
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadDish() async {
    final uri = GoRouterState.of(context).uri;
    _dishId = int.tryParse(uri.queryParameters['dishId'] ?? '');
    _quantity = int.tryParse(uri.queryParameters['quantity'] ?? '1') ?? 1;

    print('CheckoutPage: 开始加载菜品 dishId=$_dishId, quantity=$_quantity');

    if (_dishId == null) {
      print('CheckoutPage: dishId为空');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('菜品信息错误'), backgroundColor: AppTheme.errorRed),
        );
        Navigator.pop(context);
      }
      // 确保退出加载状态
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }

    try {
      print('CheckoutPage: 调用API getDishDetail($_dishId)');
      final resp = await ApiService.getDishDetail(_dishId!);
      print('CheckoutPage: API响应状态码=${resp.statusCode}, 数据=${resp.data}');

      if (resp.data['ok'] == true && mounted) {
        final dishData = resp.data['data'];
        print('CheckoutPage: 菜品数据解析成功');
        setState(() {
          _dish = DishModel.fromJson(dishData);
          _loading = false;
        });
      } else {
        print('CheckoutPage: API返回错误 ${resp.data}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.data['error'] ?? '加载菜品失败')),
          );
          Navigator.pop(context);
        }
        // 确保退出加载状态
        if (mounted) {
          setState(() => _loading = false);
        }
      }
    } catch (e, stack) {
      print('CheckoutPage: 加载异常 $e');
      print('CheckoutPage: 堆栈 $stack');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载菜品失败: $e'), backgroundColor: AppTheme.errorRed),
        );
        Navigator.pop(context);
      }
      // 确保在任何情况下都退出加载状态
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _submitOrder() async {
    if (_dish == null || _submitting) return;

    setState(() => _submitting = true);

    try {
      final resp = await ApiService.createOrder(
        items: [
          {'dishId': _dishId!, 'quantity': _quantity, 'price': _dish!.price}
        ],
        payType: _selectedPaymentMethod,
        remark: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      );

      if (resp.data['ok'] == true && mounted) {
        final orderId = resp.data['id'];
        // 统一跳到支付页（与订单列表“去支付”使用同一页面）
        context.go('/user/payment/$orderId');
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.data['error'] ?? '下单失败'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('下单失败: $e'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  double get _totalPrice {
    if (_dish == null) return 0.0;
    final price = double.tryParse(_dish!.price) ?? 0.0;
    return price * _quantity;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _dish == null) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text('确认订单'),
          backgroundColor: AppTheme.surface,
          foregroundColor: AppTheme.textPrimary,
          elevation: 0,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('确认订单'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildOrderCard(),
                const SizedBox(height: 16),
                _buildPaymentCard(),
                const SizedBox(height: 16),
                _buildRemarkCard(),
              ],
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildOrderCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // 菜品图片
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _dish!.displayImage.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        _dish!.displayImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Icon(Icons.restaurant, color: AppTheme.primaryOrange, size: 32),
                          );
                        },
                      ),
                    )
                  : const Center(
                      child: Icon(Icons.restaurant, color: AppTheme.primaryOrange, size: 32),
                    ),
            ),
            const SizedBox(width: 12),
            // 菜品信息和数量
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _dish!.name,
                    style: const TextStyle(
                      fontSize: AppTheme.fontSizeMedium,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '¥${_dish!.price}',
                        style: const TextStyle(
                          fontSize: AppTheme.fontSizeXLarge,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryOrange,
                        ),
                      ),
                      const Spacer(),
                      // 数量控制
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                              icon: const Icon(Icons.remove, size: 18),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              constraints: const BoxConstraints(minWidth: 36, minHeight: 32),
                              color: _quantity > 1 ? AppTheme.textPrimary : AppTheme.textDisabled,
                            ),
                            Container(
                              width: 40,
                              alignment: Alignment.center,
                              child: Text(
                                '$_quantity',
                                style: const TextStyle(
                                  fontSize: AppTheme.fontSizeMedium,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _quantity < 99 ? () => setState(() => _quantity++) : null,
                              icon: const Icon(Icons.add, size: 18),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              constraints: const BoxConstraints(minWidth: 36, minHeight: 32),
                              color: _quantity < 99 ? AppTheme.primaryOrange : AppTheme.textDisabled,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '支付方式',
              style: TextStyle(
                fontSize: AppTheme.fontSizeLarge,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildPaymentOption('alipay', '支付宝', Icons.account_balance_wallet_outlined, AppTheme.primaryOrange),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPaymentOption('wechat', '微信支付', Icons.payment_outlined, AppTheme.successGreen),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(String value, String label, IconData icon, Color color) {
    final isSelected = _selectedPaymentMethod == value;
    return InkWell(
      onTap: () => setState(() => _selectedPaymentMethod = value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : AppTheme.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : AppTheme.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: isSelected ? color : AppTheme.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: AppTheme.fontSizeMedium,
                  color: isSelected ? color : AppTheme.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: color, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRemarkCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '备注',
              style: TextStyle(
                fontSize: AppTheme.fontSizeLarge,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                hintText: '请输入备注信息（选填）',
                hintStyle: TextStyle(color: AppTheme.textDisabled),
                filled: true,
                fillColor: AppTheme.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppTheme.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppTheme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppTheme.primaryOrange),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
              maxLines: 3,
              maxLength: 200,
              buildCounter: (context, {required currentLength, required maxLength, required isFocused}) {
                return Text(
                  '$currentLength/$maxLength',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textDisabled,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    if (_loading || _dish == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '需支付',
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeSmall,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  Text(
                    '¥${_totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: AppTheme.fontSizeXLarge,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: _submitting ? null : _submitOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                minimumSize: const Size(120, 48),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text(
                      '提交订单',
                      style: TextStyle(fontSize: AppTheme.fontSizeLarge, fontWeight: FontWeight.w600),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
