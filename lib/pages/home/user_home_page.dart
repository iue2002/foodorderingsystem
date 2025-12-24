import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme.dart';
import '../../utils/responsive.dart';
import '../../widgets/search_bar.dart';
import '../../widgets/category_tabs.dart';
import '../../providers/dish_provider.dart';
import '../../models/dish_model.dart';

class UserHomePage extends StatefulWidget {
  const UserHomePage({super.key});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  final ScrollController _scrollController = ScrollController();
  String _selectedCategory = '全部';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final dishProvider = Provider.of<DishProvider>(context, listen: false);
    await dishProvider.loadCategories();
    await dishProvider.loadDishes();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DishProvider>(
      builder: (context, dishProvider, child) {
        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            title: const Text('阿卜点餐'),
            backgroundColor: AppTheme.surface,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.location_on,
                  color: AppTheme.primaryOrange,
                ),
                onPressed: () {
                  // 选择地址
                },
              ),
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  // 通知页面
                },
              ),
            ],
          ),
          body: dishProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    // 搜索栏
                    SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: CustomSearchBar(),
                      ),
                    ),

                    // 分类标签
                    SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        child: CategoryTabs(
                          selectedCategory: _selectedCategory,
                          onCategoryChanged: (category) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                        ),
                      ),
                    ),

                    // 菜品列表
                    dishProvider.dishes.isEmpty
                        ? SliverToBoxAdapter(
                            child: Container(
                              height: 300,
                              alignment: Alignment.center,
                              child: const Text('暂无菜品'),
                            ),
                          )
                        : SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            sliver: SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount:
                                        ResponsiveUtils.getProductGridColumns(
                                          context,
                                        ),
                                    crossAxisSpacing:
                                        ResponsiveUtils.getCardSpacing(context),
                                    mainAxisSpacing:
                                        ResponsiveUtils.getCardSpacing(context),
                                    childAspectRatio: 0.85,
                                  ),
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final dish = dishProvider.dishes[index];
                                return _buildDishCard(context, dish);
                              }, childCount: dishProvider.dishes.length),
                            ),
                          ),

                    // 底部间距
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildDishCard(BuildContext context, DishModel dish) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        side: BorderSide(color: AppTheme.border, width: 1),
      ),
      child: InkWell(
        onTap: () {
          // 点击菜品
        },
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 菜品图片
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppTheme.radiusMedium),
                      ),
                      color: AppTheme.background,
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppTheme.radiusMedium),
                      ),
                      child: Image.network(
                        dish.displayImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: AppTheme.primaryOrange.withOpacity(0.1),
                            child: Icon(
                              Icons.restaurant,
                              color: AppTheme.primaryOrange,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // 库存状态
                  if (!dish.isInStock)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '已售罄',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: AppTheme.fontSizeCaption,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // 菜品信息
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 菜品名称
                    Text(
                      dish.name,
                      style: const TextStyle(
                        fontSize: AppTheme.fontSizeMedium,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // 分类名称
                    if (dish.categoryName != null)
                      Text(
                        dish.categoryName!,
                        style: const TextStyle(
                          fontSize: AppTheme.fontSizeSmall,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    const SizedBox(height: 4),

                    // 描述
                    if (dish.description != null)
                      Text(
                        dish.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: AppTheme.fontSizeSmall,
                        ),
                      ),
                    const SizedBox(height: 8),

                    // 销量
                    Row(
                      children: [
                        const Icon(
                          Icons.shopping_cart_outlined,
                          size: 14,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '已售 ${dish.sales}',
                          style: const TextStyle(
                            fontSize: AppTheme.fontSizeSmall,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // 价格
                    Text(
                      dish.formattedPrice,
                      style: const TextStyle(
                        fontSize: AppTheme.fontSizeXLarge,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
