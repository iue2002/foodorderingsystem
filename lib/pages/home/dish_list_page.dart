import 'dart:async';
import 'package:flutter/cupertino.dart';
import '../../services/api.dart';
import '../../theme.dart';

class DishListPage extends StatefulWidget {
  const DishListPage({super.key});
  @override
  State<DishListPage> createState() => _DishListPageState();
}

class _DishListPageState extends State<DishListPage> {
  List _dishes = [];
  bool _loading = false;
  String _kw = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future _load() async {
    setState(() => _loading = true);
    try {
      final r = await ApiService.getDishes(kw: _kw);
      if (r.data != null && r.data['ok'] == true) {
        setState(() => _dishes = r.data['data'] ?? r.data['rows'] ?? []);
      }
    } catch (e) {
      // ignore
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: SizedBox(
          height: 36,
          child: CupertinoTextField(
            placeholder: '搜索菜品或描述',
            onChanged: (v) {
              _kw = v.trim();
              if (_debounce?.isActive ?? false) _debounce!.cancel();
              _debounce = Timer(const Duration(milliseconds: 400), () {
                _load();
              });
            },
            prefix: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(CupertinoIcons.search),
            ),
          ),
        ),
      ),
      child: SafeArea(
        child: _loading
            ? const Center(child: CupertinoActivityIndicator(radius: 12))
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _dishes.length,
                itemBuilder: (context, idx) {
                  final d = _dishes[idx];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CupertinoButton(
                      onPressed: () {},
                      padding: EdgeInsets.zero,
                      child: Container(
                        decoration: BoxDecoration(
                          color: CupertinoColors.systemBackground.resolveFrom(
                            context,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFEFF4),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: d['image'] != null
                                  ? Image.network(d['image'])
                                  : const Icon(CupertinoIcons.photo),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    d['name'] ?? '',
                                    style: const TextStyle(
                                      fontSize: AppTheme.fontSizeMedium,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    d['description'] ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: CupertinoColors.secondaryLabel,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '¥${d['price']?.toString() ?? ''}',
                              style: const TextStyle(
                                fontSize: AppTheme.fontSizeMedium,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
