import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme.dart';
import '../../services/api.dart';
import '../../models/dish_model.dart';
import '../../providers/auth_provider.dart';
import '../../models/order_model.dart';
import '../profile/address_list_page.dart';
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
  bool _addressLoading = false;
  AddressModel? _selectedAddress;
  final _noteController = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    // 确保在首帧之后再读取 GoRouter 的 context，避免在构建前访问导致异常
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDish();
      _loadDefaultAddress();
    });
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
          const SnackBar(
            content: Text('菜品信息错误'),
            backgroundColor: AppTheme.errorRed,
          ),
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
          SnackBar(
            content: Text('加载菜品失败: $e'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
        Navigator.pop(context);
      }
      // 确保在任何情况下都退出加载状态
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadDefaultAddress() async {
    if (!mounted) return;
    setState(() => _addressLoading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.user?.id;
      if (userId == null) {
        setState(() => _addressLoading = false);
        return;
      }

      final resp = await ApiService.getAddress(userId);
      if (resp.data['ok'] == true) {
        final list = (resp.data['data'] as List)
            .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
            .toList();
        AddressModel? def;
        if (list.isNotEmpty) {
          def = list.firstWhere(
            (a) => a.isDefaultAddress,
            orElse: () => list.first,
          );
        }
        setState(() {
          _selectedAddress = def;
          _addressLoading = false;
        });
      } else {
        setState(() => _addressLoading = false);
      }
    } catch (e) {
      setState(() => _addressLoading = false);
    }
  }

  Future<void> _submitOrder() async {
    if (_dish == null || _submitting) return;
    if (_selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请选择收货地址'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      final resp = await ApiService.createOrder(
        items: [
          {'dishId': _dishId!, 'quantity': _quantity, 'price': _dish!.price},
        ],
        addressId: _selectedAddress?.id,
        payType: 'wechat',
        remark: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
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
                _buildAddressCard(),
                const SizedBox(height: 16),
                _buildOrderCard(),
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

  Widget _buildAddressCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '收货地址',
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeLarge,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () async {
                    await context.push('/user/profile/address');
                    await _loadDefaultAddress();
                  },
                  icon: const Icon(Icons.edit_location_alt, size: 18),
                  label: const Text('管理地址'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_addressLoading)
              const Center(child: CircularProgressIndicator())
            else if (_selectedAddress == null)
              TextButton.icon(
                onPressed: () async {
                  await context.push('/user/profile/address');
                  await _loadDefaultAddress();
                },
                icon: const Icon(Icons.add_location_alt),
                label: const Text('添加收货地址'),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.person,
                        size: 16,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _selectedAddress!.consignee,
                        style: const TextStyle(
                          fontSize: AppTheme.fontSizeMedium,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.phone,
                        size: 16,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _selectedAddress!.phone,
                        style: const TextStyle(
                          fontSize: AppTheme.fontSizeSmall,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _selectedAddress!.detail,
                          style: const TextStyle(
                            fontSize: AppTheme.fontSizeSmall,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_selectedAddress!.isDefaultAddress)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '默认地址',
                        style: TextStyle(
                          color: AppTheme.primaryOrange,
                          fontSize: AppTheme.fontSizeCaption,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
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
                            child: Icon(
                              Icons.restaurant,
                              color: AppTheme.primaryOrange,
                              size: 32,
                            ),
                          );
                        },
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.restaurant,
                        color: AppTheme.primaryOrange,
                        size: 32,
                      ),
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
                              onPressed: _quantity > 1
                                  ? () => setState(() => _quantity--)
                                  : null,
                              icon: const Icon(Icons.remove, size: 18),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 32,
                              ),
                              color: _quantity > 1
                                  ? AppTheme.textPrimary
                                  : AppTheme.textDisabled,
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
                              onPressed: _quantity < 99
                                  ? () => setState(() => _quantity++)
                                  : null,
                              icon: const Icon(Icons.add, size: 18),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 32,
                              ),
                              color: _quantity < 99
                                  ? AppTheme.primaryOrange
                                  : AppTheme.textDisabled,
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
              buildCounter:
                  (
                    context, {
                    required currentLength,
                    required maxLength,
                    required isFocused,
                  }) {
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                minimumSize: const Size(120, 48),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      '提交订单',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeLarge,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
