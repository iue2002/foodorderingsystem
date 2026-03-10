import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import '../../services/api.dart';
import '../../theme.dart';
import '../../widgets/adaptive_image.dart';
import '../../config/app_config.dart';

class MerchantDishesPage extends StatefulWidget {
  const MerchantDishesPage({super.key});

  @override
  State<MerchantDishesPage> createState() => _MerchantDishesPageState();
}

class _MerchantDishesPageState extends State<MerchantDishesPage> {
  List<dynamic> _dishes = [];
  List<dynamic> _categories = [];
  bool _loading = true;
  String _kw = '';
  int? _selectedCategoryId;
  String _sortBy = 'create_time';
  bool _sortDesc = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Only call SystemChrome on mobile platforms (not web)
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          systemNavigationBarColor: Colors.transparent,
        ),
      );
    }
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
      final sortOrder = _sortDesc ? 'desc' : 'asc';
      final resp = await ApiService.getMerchantDishes(
        kw: _kw,
        categoryId: _selectedCategoryId,
        sortBy: _sortBy,
        sortOrder: sortOrder,
      );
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
    int? selectedCategoryId = dish != null
        ? dish['category_id']
        : _categories.isNotEmpty
        ? _categories[0]['id']
        : null;
    bool isUploading = false;
    bool isCropping = false;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          height: MediaQuery.of(ctx).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // 标题栏
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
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
                                final resp =
                                    await ApiService.updateMerchantDish(
                                      dish['id'],
                                      data,
                                    );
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
                Expanded(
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
                            print('=== 图片上传 onTap 被触发 ===');
                            setModalState(() => isUploading = true);
                            try {
                              print('=== 开始选择图片 ===');
                              final XFile? image = await ImagePicker()
                                  .pickImage(
                                    source: ImageSource.gallery,
                                    imageQuality: 80,
                                    maxWidth: 1920,
                                    maxHeight: 1920,
                                  );

                              print('=== ImagePicker 结果: ${image?.path} ===');

                              if (image == null) {
                                print('=== 用户取消了选择图片 ===');
                                setModalState(() => isUploading = false);
                                return;
                              }

                              print('=== 开始裁剪图片 ===');
                              setModalState(() => isCropping = true);

                              final CroppedFile? croppedFile;
                              if (kIsWeb) {
                                // Web 环境直接使用原图，不支持裁剪
                                croppedFile = null;
                              } else {
                                croppedFile = await ImageCropper().cropImage(
                                  sourcePath: image.path,
                                  aspectRatio: const CropAspectRatio(
                                    ratioX: 4.0,
                                    ratioY: 3.0,
                                  ),
                                  uiSettings: [
                                    AndroidUiSettings(
                                      toolbarTitle: '裁剪图片',
                                      toolbarColor: AppTheme.primaryOrange,
                                      toolbarWidgetColor: Colors.white,
                                      statusBarColor: AppTheme.primaryOrange,
                                      lockAspectRatio: true,
                                    ),
                                    IOSUiSettings(
                                      title: '裁剪图片',
                                      cancelButtonTitle: '取消',
                                      doneButtonTitle: '完成',
                                      aspectRatioLockEnabled: true,
                                      resetAspectRatioEnabled: false,
                                    ),
                                  ],
                                );
                              }

                              print(
                                '=== ImageCropper 结果: ${croppedFile?.path} ===',
                              );

                              if (!mounted) return;

                              // 统一处理上传逻辑
                              final dynamic fileToProcess = kIsWeb
                                  ? image
                                  : (croppedFile ?? image);
                              print(
                                '=== 开始上传图片: ${fileToProcess.runtimeType} ===',
                              );

                              // 读取文件并转换为 base64
                              final bytes = await fileToProcess.readAsBytes();
                              final base64String = base64Encode(bytes);
                              final mimeType =
                                  fileToProcess.path.endsWith('.png')
                                  ? 'image/png'
                                  : (fileToProcess.path.endsWith('.jpg') ||
                                        fileToProcess.path.endsWith('.jpeg'))
                                  ? 'image/jpeg'
                                  : 'image/jpeg';

                              final imageData =
                                  'data:$mimeType;base64,$base64String';

                              print(
                                '=== 上传结果（base64）: ${imageData.substring(0, 50)}... ===',
                              );
                              setModalState(() {
                                selectedImageUrl = imageData;
                                imageCtl.text = imageData;
                              });
                            } catch (e) {
                              print('=== 上传过程异常: $e ===');
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('上传失败: $e')),
                                );
                              }
                            } finally {
                              setModalState(() {
                                isUploading = false;
                                isCropping = false;
                              });
                            }
                          },
                          onClear: () {
                            setModalState(() {
                              selectedImageUrl = null;
                              imageCtl.text = '';
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        // 菜品名称
                        TextField(
                          controller: nameCtl,
                          decoration: InputDecoration(
                            labelText: '菜品名称',
                            hintText: '请输入菜品名称',
                            prefixIcon: const Icon(Icons.fastfood, size: 20),
                            filled: true,
                            fillColor: AppTheme.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: AppTheme.primaryOrange,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // 价格和分类
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: priceCtl,
                                decoration: InputDecoration(
                                  labelText: '价格',
                                  hintText: '请输入价格',
                                  prefixIcon: const Icon(
                                    Icons.attach_money,
                                    size: 20,
                                  ),
                                  filled: true,
                                  fillColor: AppTheme.background,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: AppTheme.primaryOrange,
                                      width: 2,
                                    ),
                                  ),
                                ),
                                keyboardType: TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildCategoryDropdown(
                                selectedCategoryId: selectedCategoryId,
                                categories: _categories,
                                onChanged: (value) {
                                  setModalState(
                                    () => selectedCategoryId = value,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // 菜品描述
                        TextField(
                          controller: descCtl,
                          decoration: InputDecoration(
                            labelText: '菜品描述',
                            hintText: '请输入菜品描述',
                            prefixIcon: const Icon(Icons.description, size: 20),
                            filled: true,
                            fillColor: AppTheme.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: AppTheme.primaryOrange,
                                width: 2,
                              ),
                            ),
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),
                        // 库存
                        TextField(
                          controller: stockCtl,
                          decoration: InputDecoration(
                            labelText: '库存数量',
                            hintText: '请输入库存',
                            prefixIcon: const Icon(
                              Icons.inventory_2_outlined,
                              size: 20,
                            ),
                            filled: true,
                            fillColor: AppTheme.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: AppTheme.primaryOrange,
                                width: 2,
                              ),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                // 底部按钮
                Container(
                  padding: const EdgeInsets.all(16),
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
      ),
    );

    if (ok != true) return;

    final data = {
      'name': nameCtl.text.trim(),
      'price': double.tryParse(priceCtl.text) ?? 0,
      'image': imageCtl.text.trim(),
      'description': descCtl.text.trim(),
      'stock': int.tryParse(stockCtl.text) ?? 0,
      'category_id': selectedCategoryId,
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
                                    childAspectRatio: 0.8,
                                  ),
                              itemCount: _dishes.length,
                              itemBuilder: (ctx, i) {
                                final d = _dishes[i] as Map<String, dynamic>;
                                return _buildDishCard(d);
                              },
                            ),
                    ),
            ),
          ],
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
                      dish['image'] != null &&
                              (dish['image'] as String).isNotEmpty
                          ? AdaptiveImage(
                              url: AppConfig.getImageUrl(dish['image'], kIsWeb),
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
              ),
            ),
            // 内容区域
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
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
                          color: inStock
                              ? AppTheme.textSecondary
                              : AppTheme.errorRed,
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

  Widget _buildCategoryDropdown({
    required int? selectedCategoryId,
    required List<dynamic> categories,
    required void Function(int?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          // 如果当前选中的分类不在可选项中（例如被过滤为热销），
          // 则传 null 避免 Dropdown 的断言失败。
          value: (() {
            if (selectedCategoryId == null) return null;
            final exists = categories
                .where((cat) => (cat['name'] as String?)?.trim() != '热销')
                .any((c) => (c['id'] as int) == selectedCategoryId);
            return exists ? selectedCategoryId : null;
          })(),
          isExpanded: true,
          hint: Row(
            children: [
              Icon(Icons.category, color: AppTheme.textSecondary, size: 20),
              const SizedBox(width: 12),
              Text(
                '选择菜品分类',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: AppTheme.fontSizeMedium,
                ),
              ),
            ],
          ),
          icon: const Icon(
            Icons.arrow_drop_down,
            color: AppTheme.textSecondary,
          ),
          dropdownColor: Colors.white,
          items: categories
              .where((cat) => (cat['name'] as String?)?.trim() != '热销')
              .map<DropdownMenuItem<int>>((category) {
                return DropdownMenuItem<int>(
                  value: category['id'] as int,
                  child: Text(
                    category['name'] ?? '',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: AppTheme.fontSizeMedium,
                    ),
                  ),
                );
              })
              .toList(),
          onChanged: onChanged,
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
      height: 180,
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border, width: 1),
      ),
      child: Stack(
        children: [
          if (imageUrl != null && imageUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AdaptiveImage(
                url: AppConfig.getImageUrl(imageUrl, kIsWeb),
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
          if (imageUrl != null && imageUrl!.isNotEmpty && !isUploading)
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
                  child: const Icon(Icons.close, color: Colors.white, size: 20),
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
