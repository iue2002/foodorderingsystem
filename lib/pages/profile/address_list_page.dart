import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme.dart';
import '../../services/api.dart';
import '../../providers/auth_provider.dart';
import '../../models/order_model.dart';

class AddressListPage extends StatefulWidget {
  const AddressListPage({super.key});

  @override
  State<AddressListPage> createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage> {
  List<AddressModel> _addresses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user == null) {
        if (mounted) {
          setState(() => _loading = false);
        }
        return;
      }

      final resp = await ApiService.getAddress(authProvider.user!.id);
      if (resp.data['ok'] == true) {
        if (mounted) {
          final addresses = (resp.data['data'] as List)
              .map((a) => AddressModel.fromJson(a as Map<String, dynamic>))
              .toList();
          setState(() {
            _addresses = addresses;
            _loading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() => _loading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.data['error']?.toString() ?? '加载失败')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载失败: $e')),
        );
      }
    }
  }

  Future<void> _showAddAddressDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            final consigneeCtrl = TextEditingController();
            final phoneCtrl = TextEditingController();
            final detailCtrl = TextEditingController();
            bool isDefault = false;

            return AlertDialog(
              title: const Text('添加收货地址'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: consigneeCtrl,
                      decoration: const InputDecoration(
                        labelText: '收货人',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: '手机号',
                        prefixIcon: Icon(Icons.phone),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: detailCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: '详细地址',
                        prefixIcon: Icon(Icons.location_on),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Checkbox(
                          value: isDefault,
                          onChanged: (value) => setState(() => isDefault = value ?? false),
                        ),
                        const Text('设为默认地址'),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (consigneeCtrl.text.trim().isEmpty ||
                        phoneCtrl.text.trim().isEmpty ||
                        detailCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text('请填写完整信息'), backgroundColor: AppTheme.errorRed),
                      );
                      return;
                    }

                    try {
                      final authProvider = Provider.of<AuthProvider>(context, listen: false);
                      final resp = await ApiService.createAddress({
                        'user_id': authProvider.user!.id,
                        'consignee': consigneeCtrl.text.trim(),
                        'phone': phoneCtrl.text.trim(),
                        'detail': detailCtrl.text.trim(),
                        'is_default': isDefault ? 1 : 0,
                      });

                      if (resp.data['ok'] == true && mounted) {
                        Navigator.pop(ctx, true);
                        await _loadAddresses();
                      } else if (mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(content: Text(resp.data['error']?.toString() ?? '添加失败'), backgroundColor: AppTheme.errorRed),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(content: Text('添加失败: $e'), backgroundColor: AppTheme.errorRed),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryOrange),
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true) {
      await _loadAddresses();
    }
  }

  Future<void> _showEditAddressDialog(AddressModel address) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            final consigneeCtrl = TextEditingController(text: address.consignee);
            final phoneCtrl = TextEditingController(text: address.phone);
            final detailCtrl = TextEditingController(text: address.detail);
            bool isDefault = address.isDefaultAddress;

            return AlertDialog(
              title: const Text('编辑收货地址'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: consigneeCtrl,
                      decoration: const InputDecoration(
                        labelText: '收货人',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: '手机号',
                        prefixIcon: Icon(Icons.phone),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: detailCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: '详细地址',
                        prefixIcon: Icon(Icons.location_on),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Checkbox(
                          value: isDefault,
                          onChanged: (value) => setState(() => isDefault = value ?? false),
                        ),
                        const Text('设为默认地址'),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (consigneeCtrl.text.trim().isEmpty ||
                        phoneCtrl.text.trim().isEmpty ||
                        detailCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text('请填写完整信息'), backgroundColor: AppTheme.errorRed),
                      );
                      return;
                    }

                    try {
                      final resp = await ApiService.updateAddress(
                        address.id,
                        {
                          'consignee': consigneeCtrl.text.trim(),
                          'phone': phoneCtrl.text.trim(),
                          'detail': detailCtrl.text.trim(),
                          'is_default': isDefault ? 1 : 0,
                        },
                      );

                      if (resp.data['ok'] == true && mounted) {
                        Navigator.pop(ctx, true);
                        await _loadAddresses();
                      } else if (mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(content: Text(resp.data['error']?.toString() ?? '更新失败'), backgroundColor: AppTheme.errorRed),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(content: Text('更新失败: $e'), backgroundColor: AppTheme.errorRed),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryOrange),
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true) {
      await _loadAddresses();
    }
  }

  Future<void> _setDefaultAddress(AddressModel address) async {
    try {
      final resp = await ApiService.updateAddress(
        address.id,
        {
          'consignee': address.consignee,
          'phone': address.phone,
          'detail': address.detail,
          'is_default': 1,
        },
      );

      if (resp.data['ok'] == true && mounted) {
        await _loadAddresses();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('已设为默认地址'), backgroundColor: AppTheme.successGreen),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(resp.data['error']?.toString() ?? '设置失败'), backgroundColor: AppTheme.errorRed),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('设置失败: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  Future<void> _deleteAddress(AddressModel address) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除地址'),
        content: Text('确定要删除地址\n${address.fullAddress}\n吗？'),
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
        final resp = await ApiService.deleteAddress(address.id);
        if (resp.data['ok'] == true && mounted) {
          await _loadAddresses();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('地址已删除'), backgroundColor: AppTheme.successGreen),
          );
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.data['error']?.toString() ?? '删除失败'), backgroundColor: AppTheme.errorRed),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('删除失败: $e'), backgroundColor: AppTheme.errorRed),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('收货地址'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _addresses.isEmpty
              ? _buildEmptyAddresses()
              : RefreshIndicator(
                  onRefresh: _loadAddresses,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _addresses.length,
                    itemBuilder: (context, index) {
                      return _buildAddressCard(_addresses[index]);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddAddressDialog,
        backgroundColor: AppTheme.primaryOrange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyAddresses() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 80,
            color: AppTheme.textDisabled,
          ),
          const SizedBox(height: 16),
          const Text(
            '暂无收货地址',
            style: TextStyle(
              fontSize: AppTheme.fontSizeXLarge,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '点击右下角添加地址',
            style: TextStyle(fontSize: AppTheme.fontSizeMedium, color: AppTheme.textDisabled),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(AddressModel address) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 默认标签
            if (address.isDefaultAddress)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryOrange,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '默认',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: AppTheme.fontSizeCaption,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        address.consignee,
                        style: const TextStyle(
                          fontSize: AppTheme.fontSizeMedium,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.phone, size: 16, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        address.phone,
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
                      const Icon(Icons.location_on, size: 16, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          address.detail,
                          style: const TextStyle(
                            fontSize: AppTheme.fontSizeSmall,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // 操作按钮
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) async {
                switch (value) {
                  case 'edit':
                    await _showEditAddressDialog(address);
                    break;
                  case 'default':
                    if (!address.isDefaultAddress) {
                      await _setDefaultAddress(address);
                    }
                    break;
                  case 'delete':
                    await _deleteAddress(address);
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: const [
                      Icon(Icons.edit, size: 18),
                      SizedBox(width: 12),
                      Text('编辑'),
                    ],
                  ),
                ),
                if (!address.isDefaultAddress)
                  PopupMenuItem(
                    value: 'default',
                    child: Row(
                      children: const [
                        Icon(Icons.star_border, size: 18),
                        SizedBox(width: 12),
                        Text('设为默认'),
                      ],
                    ),
                  ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: const [
                      Icon(Icons.delete, size: 18, color: AppTheme.errorRed),
                      SizedBox(width: 12),
                      Text('删除', style: TextStyle(color: AppTheme.errorRed)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
