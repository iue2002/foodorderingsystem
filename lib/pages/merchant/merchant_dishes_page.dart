import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/api.dart';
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
    final descCtl = TextEditingController(text: dish?['description'] ?? '');
    final stockCtl = TextEditingController(
      text: dish != null ? (dish['stock'] ?? 0).toString() : '0',
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(dish == null ? '新建菜品' : '编辑菜品'),
        content: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 8.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: nameCtl,
                  decoration: const InputDecoration(labelText: '名称'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: priceCtl,
                  decoration: const InputDecoration(labelText: '价格'),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: imageCtl,
                  decoration: const InputDecoration(labelText: '图片 URL'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtl,
                  decoration: const InputDecoration(labelText: '描述'),
                  maxLines: 3,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: stockCtl,
                  decoration: const InputDecoration(labelText: '库存'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('保存'),
          ),
        ],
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
      body: _loading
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
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _dishes.length,
                      itemBuilder: (ctx, i) {
                        final d = _dishes[i] as Map<String, dynamic>;
                        return Card(
                          child: ListTile(
                            leading:
                                d['image'] != null &&
                                    (d['image'] as String).isNotEmpty
                                ? AdaptiveImage(
                                    url: d['image'],
                                    width: 56,
                                    height: 56,
                                    borderRadius: 8,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.fastfood, size: 40),
                            title: Text(d['name'] ?? ''),
                            subtitle: Text(
                              '¥${d['price'] ?? 0} • 库存 ${d['stock'] ?? 0}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => _showEditDialog(d),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => _deleteDish(d['id']),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditDialog(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}
