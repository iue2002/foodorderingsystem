import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import '../../theme.dart';
import '../../services/api.dart';
import '../../providers/dish_provider.dart';
import '../../providers/admin_provider.dart';
import '../../models/dish_model.dart';
import '../../config/app_config.dart';
import '../../widgets/adaptive_image.dart';

class DishesManagementPage extends StatefulWidget {
  const DishesManagementPage({super.key});

  @override
  State<DishesManagementPage> createState() => _DishesManagementPageState();
}

class _DishesManagementPageState extends State<DishesManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _categories = [];
  List<DishModel> _dishes = [];
  bool _loading = true;
  String _kw = '';
  int? _selectedCategoryId;
  String _sortBy = 'create_time';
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
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final sortOrder = _sortDesc ? 'desc' : 'asc';
      final dishProvider = Provider.of<DishProvider>(context, listen: false);
      final resp = await ApiService.dio.get(
        '/dishes',
        queryParameters: {
          if (_kw.isNotEmpty) 'kw': _kw,
          if (_selectedCategoryId != null) 'categoryId': _selectedCategoryId,
          'sortBy': _sortBy,
          'sortOrder': sortOrder,
        },
      );
      if (resp.data['ok'] == true) {
        if (!mounted) return;
        setState(() {
          _dishes = List<DishModel>.from(
            (resp.data['data'] as List).map((d) => DishModel.fromJson(d)),
          );

          // 客户端排序
          if (_sortBy == 'create_time') {
            _dishes.sort((a, b) {
              final aTime = a.createTime ?? '';
              final bTime = b.createTime ?? '';
              return _sortDesc
                  ? bTime.compareTo(aTime)
                  : aTime.compareTo(bTime);
            });
          } else if (_sortBy == 'price') {
            _dishes.sort((a, b) {
              return _sortDesc
                  ? b.priceValue.compareTo(a.priceValue)
                  : a.priceValue.compareTo(b.priceValue);
            });
          } else if (_sortBy == 'sales') {
            _dishes.sort((a, b) {
              return _sortDesc
                  ? b.sales.compareTo(a.sales)
                  : a.sales.compareTo(b.sales);
            });
          } else if (_sortBy == 'stock') {
            _dishes.sort((a, b) {
              return _sortDesc
                  ? b.stock.compareTo(a.stock)
                  : a.stock.compareTo(b.stock);
            });
          }

          _loading = false;
        });
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(resp.data['error']?.toString() ?? '加载失败')),
        );
        setState(() => _loading = false);
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载失败: $e')));
      setState(() => _loading = false);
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

  void _toggleDishStatus(DishModel dish) async {
    final admin = Provider.of<AdminProvider>(context, listen: false);
    final newStatus = dish.status == 1 ? 0 : 1;

    final success = await admin.toggleDishStatus(dish.id, newStatus);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newStatus == 1 ? '菜品已上架' : '菜品已下架'),
          backgroundColor: newStatus == 1
              ? AppTheme.successGreen
              : AppTheme.warningYellow,
        ),
      );
      _load();
    }
  }

  void _deleteDish(DishModel dish) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除菜品'),
        content: Text('确定要删除菜品 "${dish.name}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ApiService.deleteDish(dish.id);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('已删除')));
          _load();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('删除失败: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: SizedBox(
          height: 40,
          child: TextField(
            controller: _searchController,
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
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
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
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                    childAspectRatio: 0.78,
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
                      dish.image != null && dish.image!.isNotEmpty
                          ? AdaptiveImage(
                              url: AppConfig.getImageUrl(dish.image, kIsWeb),
                              width: double.infinity,
                              height: double.infinity,
                              borderRadius: 12,
                              fit: BoxFit.cover,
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
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 菜品名称
                  Text(
                    dish.name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  // 价格和库存
                  Row(
                    children: [
                      Text(
                        dish.formattedPrice,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryOrange,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '库存:${dish.stock}',
                        style: TextStyle(
                          fontSize: 10,
                          color: inStock
                              ? AppTheme.textSecondary
                              : AppTheme.errorRed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  // 操作按钮
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _toggleDishStatus(dish),
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            height: 26,
                            alignment: Alignment.center,
                            child: Text(
                              dish.status == 1 ? '下架' : '上架',
                              style: TextStyle(
                                color: dish.status == 1
                                    ? AppTheme.errorRed
                                    : AppTheme.successGreen,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: InkWell(
                          onTap: () => _deleteDish(dish),
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            height: 26,
                            alignment: Alignment.center,
                            child: const Text(
                              '删除',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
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
      {'value': 'stock', 'label': '库存', 'icon': Icons.inventory_2},
      {'value': 'price', 'label': '价格', 'icon': Icons.monetization_on},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Wrap(
            direction: Axis.horizontal,
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: sortOptions.map((opt) {
              final value = opt['value'] as String;
              final isSelected = _sortBy == value;
              return GestureDetector(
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
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryOrange
                        : AppTheme.background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        opt['icon'] as IconData,
                        size: 14,
                        color: isSelected
                            ? Colors.white
                            : AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        opt['label'] as String,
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
                      if (isSelected) ...[
                        const SizedBox(width: 2),
                        Icon(
                          _sortDesc ? Icons.arrow_downward : Icons.arrow_upward,
                          size: 12,
                          color: Colors.white,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
