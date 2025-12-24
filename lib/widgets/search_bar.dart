import 'package:flutter/material.dart';
import '../theme.dart';

class CustomSearchBar extends StatefulWidget {
  const CustomSearchBar({super.key});

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final TextEditingController _controller = TextEditingController();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isFocused ? AppTheme.primaryOrange : AppTheme.border,
          width: _isFocused ? 2 : 1,
        ),
        boxShadow: _isFocused ? AppTheme.cardShadow : null,
      ),
      child: TextField(
        controller: _controller,
        onTap: () {
          setState(() {
            _isFocused = true;
          });
        },
        onSubmitted: (value) {
          // 执行搜索
          setState(() {
            _isFocused = false;
          });
        },
        decoration: InputDecoration(
          hintText: '搜索商家或菜品',
          prefixIcon: Icon(
            Icons.search,
            color: _isFocused ? AppTheme.primaryOrange : AppTheme.textSecondary,
          ),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          hintStyle: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: AppTheme.fontSizeMedium,
          ),
        ),
      ),
    );
  }
}
