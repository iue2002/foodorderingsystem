import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme.dart';
import '../../providers/dish_provider.dart';
import '../../providers/admin_provider.dart';
import '../../models/dish_model.dart';

class DishesManagementPage extends StatefulWidget {
  const DishesManagementPage({super.key});

  @override
  State<DishesManagementPage> createState() => _DishesManagementPageState();
}

class _DishesManagementPageState extends State<DishesManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedCategory = 0;

  @override
  void initState() {
    super.initState();
    // 页面加载时自动获取菜品数据
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDishes();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadDishes() async {
    final dishProvider = Provider.of<DishProvider>(context, listen: false);
    final success = await dishProvider.loadDishes(refresh: true);

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('加载菜品失败：${dishProvider.errorMessage ?? '未知错误'}'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  void _toggleDishStatus(DishModel dish) async {
    final admin = Provider.of<AdminProvider>(context, listen: false);
    final newStatus = dish.status == 1 ? 0 : 1;

    final success = await admin.toggleDishStatus(dish.id, newStatus);
    if (success && mounted) {
      final dishProvider = Provider.of<DishProvider>(context, listen: false);
      dishProvider.updateDishStatus(dish.id, newStatus);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newStatus == 1 ? '菜品已上架' : '菜品已下架'),
          backgroundColor: newStatus == 1
              ? AppTheme.successGreen
              : AppTheme.warningYellow,
        ),
      );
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
      final dishProvider = Provider.of<DishProvider>(context, listen: false);
      final success = await dishProvider.deleteDish(dish.id);
      if (success && mounted) {
        _loadDishes();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dishProvider = Provider.of<DishProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('菜品管理'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadDishes),
        ],
      ),
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          // 搜索栏
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '搜索菜品',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadDishes();
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  borderSide: BorderSide(color: AppTheme.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  borderSide: BorderSide(color: AppTheme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  borderSide: BorderSide(
                    color: AppTheme.primaryOrange,
                    width: 2,
                  ),
                ),
              ),
              onChanged: (value) {
                // 搜索功能 - 延迟搜索避免频繁请求
              },
              onSubmitted: (value) {
                // 回车搜索
                if (value.isNotEmpty) {
                  dishProvider.searchDishes(value);
                } else {
                  _loadDishes();
                }
              },
            ),
          ),

          // 分类筛选（均匀横向分布，无对勾，点击立即生效）
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _buildCategoryChip(0, '全部'),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _buildCategoryChip(1, '热销'),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _buildCategoryChip(2, '主食'),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _buildCategoryChip(3, '小食'),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _buildCategoryChip(4, '饮品'),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _buildCategoryChip(5, '甜品'),
                  ),
                ),
              ],
            ),
          ),

          // 菜品列表
          Expanded(
            child: dishProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : dishProvider.dishes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.restaurant_outlined,
                          size: 64,
                          color: AppTheme.textDisabled,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '暂无菜品',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: AppTheme.fontSizeMedium,
                          ),
                        ),
                        if (dishProvider.errorMessage != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            dishProvider.errorMessage!,
                            style: TextStyle(
                              color: AppTheme.errorRed,
                              fontSize: AppTheme.fontSizeSmall,
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: dishProvider.dishes.length,
                    separatorBuilder: (_, __) =>
                        Divider(color: AppTheme.border),
                    itemBuilder: (context, index) {
                      final dish = dishProvider.dishes[index];
                      return _buildDishCard(dish);
                    },
                  ),
          ),
          // 底部间距，防止底部导航栏遮挡内容
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(int category, String label) {
    final isSelected = _selectedCategory == category;
    final dishProvider = Provider.of<DishProvider>(context, listen: false);

    return GestureDetector(
      onTap: () async {
        setState(() {
          _selectedCategory = category;
        });
        // 立即按分类筛选（无对勾、无动画）
        dishProvider.setCategoryFilter(category == 0 ? null : category);
        await dishProvider.loadDishes(refresh: true);
      },
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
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
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? AppTheme.primaryOrange : AppTheme.textPrimary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildDishCard(DishModel dish) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // 菜品图片
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              child: dish.image != null && dish.image!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppTheme.radiusMedium,
                      ),
                      child: Image.network(
                        dish.image!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.restaurant,
                            size: 40,
                            color: AppTheme.textSecondary,
                          );
                        },
                      ),
                    )
                  : const Icon(
                      Icons.restaurant,
                      size: 40,
                      color: AppTheme.textSecondary,
                    ),
            ),
            const SizedBox(width: 12),
            // 菜品信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dish.name,
                    style: const TextStyle(
                      fontSize: AppTheme.fontSizeMedium,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '¥${dish.price}',
                    style: const TextStyle(
                      fontSize: AppTheme.fontSizeLarge,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                  if (dish.description != null &&
                      dish.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      dish.description!,
                      style: const TextStyle(
                        fontSize: AppTheme.fontSizeSmall,
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // 状态标签
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: dish.status == 1
                              ? AppTheme.successGreen.withOpacity(0.1)
                              : AppTheme.textSecondary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusSmall,
                          ),
                        ),
                        child: Text(
                          dish.status == 1 ? '已上架' : '已下架',
                          style: TextStyle(
                            fontSize: AppTheme.fontSizeCaption,
                            color: dish.status == 1
                                ? AppTheme.successGreen
                                : AppTheme.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // 操作按钮
                      IconButton(
                        icon: Icon(
                          dish.status == 1 ? Icons.block : Icons.check_circle,
                          color: dish.status == 1
                              ? AppTheme.warningYellow
                              : AppTheme.successGreen,
                        ),
                        onPressed: () => _toggleDishStatus(dish),
                        tooltip: dish.status == 1 ? '下架' : '上架',
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: AppTheme.errorRed,
                        ),
                        onPressed: () => _deleteDish(dish),
                        tooltip: '删除',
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
}
