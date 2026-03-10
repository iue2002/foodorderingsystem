import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../theme.dart';
import '../../widgets/adaptive_image.dart';
import '../../services/api.dart';
import '../../providers/dish_provider.dart';
import '../../models/dish_model.dart';

class UserHomePage extends StatefulWidget {
  const UserHomePage({super.key});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  List<DishModel> _dishes = [];
  List<dynamic> _categories = [];
  bool _loading = true;
  String _kw = '';
  int? _selectedCategoryId;
  String? _sortBy = null;
  bool _sortDesc = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _load();
    _loadCategories();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final dishProvider = Provider.of<DishProvider>(context, listen: false);
      print('UserHomePage _load - categoryId: $_selectedCategoryId, kw: $_kw');
      final resp = await ApiService.getDishes(
        kw: _kw,
        categoryId: _selectedCategoryId,
        page: 1,
        limit: 100,
      );
      print('UserHomePage _load - response: ${resp.data}');
      if (resp.data['ok'] == true) {
        if (!mounted) return;
        List<DishModel> allDishes = List<DishModel>.from(
          (resp.data['data'] as List).map((d) => DishModel.fromJson(d)),
        );

        // 客户端排序
        if (_sortBy == 'create_time') {
          allDishes.sort((a, b) {
            final aTime = a.createTime ?? '';
            final bTime = b.createTime ?? '';
            return _sortDesc ? bTime.compareTo(aTime) : aTime.compareTo(bTime);
          });
        } else if (_sortBy == 'price') {
          allDishes.sort((a, b) {
            return _sortDesc
                ? b.priceValue.compareTo(a.priceValue)
                : a.priceValue.compareTo(b.priceValue);
          });
        } else if (_sortBy == 'sales') {
          allDishes.sort((a, b) {
            return _sortDesc
                ? b.sales.compareTo(a.sales)
                : a.sales.compareTo(b.sales);
          });
        }

        setState(() => _dishes = allDishes);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(resp.data['error']?.toString() ?? '加载失败')),
        );
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载失败: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadCategories() async {
    try {
      final resp = await ApiService.dio.get('/categories');
      if (resp.data['ok'] == true) {
        if (mounted) {
          setState(
            () => _categories = List<dynamic>.from(resp.data['data'] ?? []),
          );
        }
      }
    } catch (e) {
      print('加载分类失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: SizedBox(
          height: 40,
          child: TextField(
            decoration: const InputDecoration(
              hintText: '搜索菜品',
              prefixIcon: Icon(Icons.search),
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
            onChanged: (v) {
              _kw = v.trim();
              if (_debounce?.isActive ?? false) _debounce!.cancel();
              _debounce = Timer(
                const Duration(milliseconds: 300),
                () => _load(),
              );
            },
          ),
        ),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppTheme.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            // 分类标签
            _buildCategoryTabs(),
            // 排序按钮
            _buildSortBar(),
            // 菜品列表
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: _dishes.isEmpty
                          ? ListView(
                              children: const [
                                SizedBox(height: 200),
                                Center(child: Text('暂无菜品')),
                              ],
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.75,
                                  ),
                              itemCount: _dishes.length,
                              itemBuilder: (ctx, i) {
                                return _buildDishCard(_dishes[i]);
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDishCard(DishModel dish) {
    final inStock = dish.stock > 0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 图片容器 - 4:3 比例，带四个圆角
            Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Stack(
                    children: [
                      dish.displayImage.isNotEmpty
                          ? Image.network(
                              dish.displayImage,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: AppTheme.background,
                                  child: const Center(
                                    child: Icon(
                                      Icons.fastfood,
                                      size: 48,
                                      color: AppTheme.textDisabled,
                                    ),
                                  ),
                                );
                              },
                            )
                          : Container(
                              color: AppTheme.background,
                              child: const Center(
                                child: Icon(
                                  Icons.fastfood,
                                  size: 48,
                                  color: AppTheme.textDisabled,
                                ),
                              ),
                            ),
                      // 库存状态标签
                      if (!inStock)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.errorRed,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              '已售罄',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            // 内容区域
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 菜品名称
                  Text(
                    dish.name,
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeSmall,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // 价格和店铺名
                  Row(
                    children: [
                      Text(
                        dish.formattedPrice,
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeMedium,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryOrange,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        dish.shopName ?? '',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppTheme.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // 下单按钮
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: inStock ? () => _showOrderModal(dish) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryOrange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        inStock ? '立即下单' : '已售罄',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 显示订单弹窗
  void _showOrderModal(DishModel dish) {
    // 直接跳到确认订单页，统一使用同一确认/支付流程
    context.go('/user/checkout?dishId=${dish.id}&quantity=1');
  }

  // 分类标签
  Widget _buildCategoryTabs() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Wrap(
            direction: Axis.horizontal,
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.start,
            children: [
              _buildCategoryChip(null, '全部'),
              ..._categories
                  .where((cat) => (cat['name'] as String?)?.trim() != '热销')
                  .map(
                    (cat) => _buildCategoryChip(
                      cat['id'] as int,
                      cat['name'] as String,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(int? categoryId, String label) {
    final isSelected = _selectedCategoryId == categoryId;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedCategoryId = categoryId;
          });
          _load();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primaryOrange.withOpacity(0.15)
                : AppTheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppTheme.primaryOrange : AppTheme.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? AppTheme.primaryOrange : AppTheme.textPrimary,
              fontSize: AppTheme.fontSizeSmall,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  // 排序按钮
  Widget _buildSortBar() {
    final sortOptions = [
      {'value': 'create_time', 'label': '上架时间', 'icon': Icons.access_time},
      {'value': 'sales', 'label': '销量', 'icon': Icons.shopping_cart},
      {'value': 'price', 'label': '价格', 'icon': Icons.monetization_on},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        child: Row(
          children: sortOptions.map((opt) {
            final value = opt['value'] as String;
            final isSelected = _sortBy == value;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      if (_sortBy == value) {
                        _sortDesc = !_sortDesc;
                      } else {
                        _sortBy = value;
                        _sortDesc = true;
                      }
                    });
                    _load();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primaryOrange
                          : AppTheme.background,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          opt['icon'] as IconData,
                          size: 14,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            opt['label'] as String,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                              fontSize: AppTheme.fontSizeSmall,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 4),
                          Icon(
                            _sortDesc
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            size: 12,
                            color: Colors.white,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
