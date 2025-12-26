import 'dart:convert';
import 'dart:io' show File;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme.dart';
import '../../services/api.dart';
import '../../widgets/adaptive_image.dart';

class MerchantProfilePage extends StatefulWidget {
  const MerchantProfilePage({super.key});

  @override
  State<MerchantProfilePage> createState() => _MerchantProfilePageState();
}

class _MerchantProfilePageState extends State<MerchantProfilePage> {
  final _nameCtl = TextEditingController();
  final _descCtl = TextEditingController();
  final _imageCtl = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _imagePreview;
  String _status = 'pending';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final resp = await ApiService.getMerchantShop();
      if (resp.data['ok'] == true) {
        final s = resp.data['data'];
        if (s != null) {
          _nameCtl.text = s['name'] ?? '';
          _descCtl.text = s['description'] ?? '';
          _imageCtl.text = s['image'] ?? '';
          _imagePreview = s['image'];
          _status = s['status'] ?? 'pending';
        }
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('获取店铺信息失败')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('获取店铺信息失败: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final data = {
        'name': _nameCtl.text.trim(),
        'description': _descCtl.text.trim(),
        'image': _imageCtl.text.trim(),
        'status': _status,
      };
      final resp = await ApiService.updateMerchantShop(data);
      if (resp.data['ok'] == true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('保存成功')));
        await _load();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('保存失败')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('保存失败: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickAndUploadImage() async {
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final base64Str = base64Encode(bytes);
      final mime = file.mimeType ?? 'image/png';
      final dataUri = 'data:$mime;base64,$base64Str';
      setState(() {
        _imagePreview = dataUri;
        _imageCtl.text = dataUri;
      });

      // upload to backend (save to DB)
      final resp = await ApiService.uploadMerchantImageBase64(dataUri);
      if (resp.data['ok'] == true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('图片已保存到数据库')));
        await _load();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('图片保存失败')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('图片处理失败: $e')));
    }
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _descCtl.dispose();
    _imageCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('店铺设置'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppTheme.background,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: AdaptiveImage(
                      url: _imagePreview,
                      width: 120,
                      height: 120,
                      borderRadius: 8,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _imageCtl,
                    decoration: const InputDecoration(
                      labelText: '图片（支持 URL 或 本地上传）',
                    ),
                    maxLines: 2,
                    onChanged: (v) {
                      setState(
                        () =>
                            _imagePreview = v.trim().isEmpty ? null : v.trim(),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: _pickAndUploadImage,
                        child: const Text('选择本地图片并保存到DB'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text('或粘贴图片 URL 到上方并保存', softWrap: true)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameCtl,
                    decoration: const InputDecoration(labelText: '店铺名称'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descCtl,
                    decoration: const InputDecoration(labelText: '店铺描述'),
                    maxLines: 4,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('营业状态：'),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _status,
                        items: const [
                          DropdownMenuItem(
                            value: 'pending',
                            child: Text('待审核'),
                          ),
                          DropdownMenuItem(value: 'active', child: Text('营业中')),
                          DropdownMenuItem(
                            value: 'rejected',
                            child: Text('已拒绝'),
                          ),
                          DropdownMenuItem(value: 'locked', child: Text('已锁定')),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const CircularProgressIndicator()
                        : const Text('保存'),
                  ),
                  // 底部间距，防止底部导航栏遮挡内容
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }
}
