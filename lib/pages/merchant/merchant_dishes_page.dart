import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api.dart';
import '../../services/upload_service.dart';
import '../../theme.dart';
import '../../widgets/adaptive_image.dart';

class MerchantDishesPage extends StatefulWidget {
  const MerchantDishesPage({super.key});

  @override
  State<MerchantDishesPage> createState() => _MerchantDishesPageState();
}

class _MerchantDishesPageState extends State<MerchantDishesPage> {
  List<dynamic> _dishes = [];
  bool _loading = true;
  String _kw = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.transparent,
      ),
    );
    _load();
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
      final resp = await ApiService.getMerchantDishes(kw: _kw);
      if (resp.data['ok'] == true) {
        if (!mounted) return;
        setState(() => _dishes = List<dynamic>.from(resp.data['data'] ?? []));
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

  Future<void> _showEditDialog([Map<String, dynamic>? dish]) async {
    final nameCtl = TextEditingController(text: dish?['name'] ?? '');
    final priceCtl = TextEditingController(
      text: dish != null ? dish['price'].toString() : '',
    );
    final imageCtl = TextEditingController(text: dish?['image'] ?? '');
    String? selectedImageUrl = dish?['image'];
    final descCtl = TextEditingController(text: dish?['description'] ?? '');
    final stockCtl = TextEditingController(
      text: dish != null ? (dish['stock'] ?? 0).toString() : '0',
    );
    bool isUploading = false;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 顶部拖动指示器
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.textDisabled,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // 标题
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Text(
                        dish == null ? '新建菜品' : '编辑菜品',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeXLarge,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      // 下架按钮（仅编辑时显示）
                      if (dish != null)
                        TextButton.icon(
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('确认下架'),
                                content: const Text('确定要下架该菜品吗？'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('取消'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppTheme.errorRed,
                                    ),
                                    child: const Text('下架'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              try {
                                final data = {'stock': 0};
                                final resp = await ApiService.updateMerchantDish(dish['id'], data);
                                if (resp.data['ok'] == true) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('已下架')),
                                    );
                                  }
                                  if (mounted) Navigator.pop(ctx, false);
                                  await _load();
                                }
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('操作失败: $e')),
                                  );
                                }
                              }
                            }
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('下架'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.errorRed,
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // 表单内容
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 图片上传区域
                        _buildImagePicker(
                          imageUrl: selectedImageUrl,
                          isUploading: isUploading,
                          onTap: () async {
                            setModalState(() => isUploading = true);
                            try {
                              final url = await UploadService.pickAndUploadImage(
                                type: 'dishes',
                              );
                              if (url != null) {
                                setModalState(() {
                                  selectedImageUrl = url;
                                  imageCtl.text = url;
                                });
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('上传失败: $e')),
                                );
                              }
                            } finally {
                              setModalState(() => isUploading = false);
                            }
                          },
                          onClear: () {
                            setModalState(() {
                              selectedImageUrl = null;
                              imageCtl.text = '';
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildFormField(
                          controller: nameCtl,
                          label: '菜品名称',
                          icon: Icons.fastfood,
                          placeholder: '请输入菜品名称',
                        ),
                        const SizedBox(height: 16),
                        _buildFormField(
                          controller: priceCtl,
                          label: '价格',
                          icon: Icons.attach_money,
                          placeholder: '请输入价格',
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                        ),
                        const SizedBox(height: 16),
                        _buildFormField(
                          controller: imageCtl,
                          label: '图片链接',
                          icon: Icons.link,
                          placeholder: '或直接输入图片URL',
                        ),
                        const SizedBox(height: 16),
                        _buildFormField(
                          controller: descCtl,
                          label: '菜品描述',
                          icon: Icons.description,
                          placeholder: '请输入菜品描述',
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),
                        _buildFormField(
                          controller: stockCtl,
                          label: '库存数量',
                          icon: Icons.inventory_2_outlined,
                          placeholder: '请输入库存',
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 顶部拖动指示器
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textDisabled,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // 标题
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      dish == null ? '新建菜品' : '编辑菜品',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeXLarge,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    // 下架按钮（仅编辑时显示）
                    if (dish != null)
                      TextButton.icon(
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('确认下架'),
                              content: const Text('确定要下架该菜品吗？'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('取消'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppTheme.errorRed,
                                  ),
                                  child: const Text('下架'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            try {
                              final data = {'stock': 0};
                              final resp = await ApiService.updateMerchantDish(dish['id'], data);
                              if (resp.data['ok'] == true) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('已下架')),
                                  );
                                }
                                if (mounted) Navigator.pop(ctx, false);
                                await _load();
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('操作失败: $e')),
                                );
                              }
                            }
                          }
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('下架'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.errorRed,
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // 表单内容
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildFormField(
                        controller: nameCtl,
                        label: '菜品名称',
                        icon: Icons.fastfood,
                        placeholder: '请输入菜品名称',
                      ),
                      const SizedBox(height: 16),
                      _buildFormField(
                        controller: priceCtl,
                        label: '价格',
                        icon: Icons.attach_money,
                        placeholder: '请输入价格',
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                      ),
                      const SizedBox(height: 16),
                      _buildFormField(
                        controller: imageCtl,
                        label: '图片链接',
                        icon: Icons.image,
                        placeholder: '请输入图片URL',
                      ),
                      const SizedBox(height: 16),
                      _buildFormField(
                        controller: descCtl,
                        label: '菜品描述',
                        icon: Icons.description,
                        placeholder: '请输入菜品描述',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      _buildFormField(
                        controller: stockCtl,
                        label: '库存数量',
                        icon: Icons.inventory_2_outlined,
                        placeholder: '请输入库存',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              // 底部按钮
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('取消'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: AppTheme.primaryOrange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('保存'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (ok != true) return;

    final data = {
      'name': nameCtl.text.trim(),
      'price': double.tryParse(priceCtl.text) ?? 0,
      'image': imageCtl.text.trim(),
      'description': descCtl.text.trim(),
      'stock': int.tryParse(stockCtl.text) ?? 0,
    };

    try {
      if (dish == null) {
        final resp = await ApiService.createMerchantDish(data);
        if (resp.data['ok'] == true) {
          if (mounted)
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('创建成功')));
          await _load();
        } else {
          if (mounted)
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(resp.data['error']?.toString() ?? '创建失败')),
            );
        }
      } else {
        final resp = await ApiService.updateMerchantDish(dish['id'], data);
        if (resp.data['ok'] == true) {
          if (mounted)
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('更新成功')));
          await _load();
        } else {
          if (mounted)
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(resp.data['error']?.toString() ?? '更新失败')),
            );
        }
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('操作失败: $e')));
    }
  }

  Future<void> _deleteDish(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认'),
        content: const Text('确定删除该菜品？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final resp = await ApiService.deleteMerchantDish(id);
      if (resp.data['ok'] == true) {
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('已删除')));
        await _load();
      } else {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.data['error']?.toString() ?? '删除失败')),
          );
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('删除失败: $e')));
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
              hintText: '搜索本店菜品',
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
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: _dishes.length,
                      itemBuilder: (ctx, i) {
                        final d = _dishes[i] as Map<String, dynamic>;
                        return _buildDishCard(d);
                      },
                    ),
            ),
        ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditDialog(null),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDishCard(Map<String, dynamic> dish) {
    final stock = (dish['stock'] ?? 0) as int;
    final inStock = stock > 0;
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showEditDialog(dish),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 图片区域
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      color: AppTheme.background,
                    ),
                    child: dish['image'] != null && (dish['image'] as String).isNotEmpty
                        ? AdaptiveImage(
                            url: dish['image'],
                            width: double.infinity,
                            height: double.infinity,
                            borderRadius: 0,
                            fit: BoxFit.cover,
                          )
                        : Icon(
                            Icons.fastfood,
                            size: 48,
                            color: AppTheme.textDisabled,
                          ),
                  ),
                  // 库存状态标签
                  if (!inStock)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.errorRed,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '已售罄',
                          style: const TextStyle(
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
            // 内容区域
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 菜品名称
                  Text(
                    dish['name'] ?? '',
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeMedium,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  // 价格和库存
                  Row(
                    children: [
                      Text(
                        '¥${dish['price'] ?? 0}',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeLarge,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryOrange,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '库存: $stock',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeSmall,
                          color: inStock ? AppTheme.textSecondary : AppTheme.errorRed,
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

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String placeholder,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: placeholder,
          prefixIcon: Icon(icon, color: AppTheme.textSecondary),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          labelStyle: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: AppTheme.fontSizeMedium,
          ),
          hintStyle: TextStyle(
            color: AppTheme.textDisabled,
          ),
        ),
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: TextStyle(
          fontSize: AppTheme.fontSizeMedium,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _buildImagePicker({
    String? imageUrl,
    required bool isUploading,
    required VoidCallback onTap,
    required VoidCallback onClear,
  }) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.border,
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          if (imageUrl != null && imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AdaptiveImage(
                url: imageUrl,
                width: double.infinity,
                height: double.infinity,
                borderRadius: 0,
                fit: BoxFit.cover,
              ),
            )
          else
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 48,
                    color: AppTheme.textDisabled,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '点击上传菜品图片',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: AppTheme.fontSizeMedium,
                    ),
                  ),
                ],
              ),
            ),
          if (isUploading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          if (imageUrl != null && imageUrl.isNotEmpty && !isUploading)
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: onClear,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
