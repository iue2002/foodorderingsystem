import 'package:flutter/material.dart';
import '../theme.dart';

class ToastUtils {
  static void showSuccess(String message, {BuildContext? context}) {
    _showToast(
      message,
      backgroundColor: AppTheme.successGreen,
      icon: Icons.check_circle,
      context: context,
    );
  }

  static void showError(String message, {BuildContext? context}) {
    _showToast(
      message,
      backgroundColor: AppTheme.errorRed,
      icon: Icons.error,
      context: context,
    );
  }

  static void showInfo(String message, {BuildContext? context}) {
    _showToast(
      message,
      backgroundColor: AppTheme.infoBlue,
      icon: Icons.info,
      context: context,
    );
  }

  static void showWarning(String message, {BuildContext? context}) {
    _showToast(
      message,
      backgroundColor: AppTheme.warningYellow,
      icon: Icons.warning,
      context: context,
    );
  }

  static void _showToast(
    String message, {
    Color backgroundColor = Colors.grey,
    IconData icon = Icons.info,
    BuildContext? context,
  }) {
    if (context == null) {
      // 如果没有传入context，使用全局方式显示toast
      _showGlobalToast(message, backgroundColor: backgroundColor, icon: icon);
    } else {
      _showContextToast(
        context,
        message,
        backgroundColor: backgroundColor,
        icon: icon,
      );
    }
  }

  static void _showContextToast(
    BuildContext context,
    String message, {
    Color backgroundColor = Colors.grey,
    IconData icon = Icons.info,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 50,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: _ToastWidget(
            message: message,
            backgroundColor: backgroundColor,
            icon: icon,
            onRemove: () => overlayEntry.remove(),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    // 3秒后自动移除
    Future.delayed(const Duration(seconds: 3), () {
      if (overlayEntry.mounted) {
        overlayEntry.remove();
      }
    });
  }

  static void _showGlobalToast(
    String message, {
    Color backgroundColor = Colors.grey,
    IconData icon = Icons.info,
  }) {
    // 这里可以使用全局toast库，如fluttertoast
    // 为了简单起见，这里使用print代替
    print('Toast: $message');

    // 如果项目中使用了fluttertoast，可以这样使用：
    // Fluttertoast.showToast(
    //   msg: message,
    //   toastLength: Toast.LENGTH_SHORT,
    //   gravity: ToastGravity.TOP,
    //   backgroundColor: backgroundColor,
    //   textColor: Colors.white,
    //   fontSize: 16.0,
    // );
  }
}

class _ToastWidget extends StatefulWidget {
  final String message;
  final Color backgroundColor;
  final IconData icon;
  final VoidCallback onRemove;

  const _ToastWidget({
    required this.message,
    required this.backgroundColor,
    required this.icon,
    required this.onRemove,
  });

  @override
  _ToastWidgetState createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: Transform.translate(
            offset: Offset(0, -50 * (1 - _animation.value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLarge, vertical: AppTheme.spacingMedium),
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: AppTheme.spacingSmall,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, color: Colors.white, size: AppTheme.fontSizeNormal),
            const SizedBox(width: AppTheme.spacingSmall),
            Flexible(
              child: Text(
                widget.message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: AppTheme.fontSizeMedium,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppTheme.spacingSmall),
            GestureDetector(
              onTap: widget.onRemove,
              child: Icon(Icons.close, color: Colors.white, size: AppTheme.fontSizeNormal),
            ),
          ],
        ),
      ),
    );
  }
}

// 扩展方法，方便在Context中直接调用
extension ToastContext on BuildContext {
  void showSuccess(String message) =>
      ToastUtils.showSuccess(message, context: this);
  void showError(String message) =>
      ToastUtils.showError(message, context: this);
  void showInfo(String message) =>
      ToastUtils.showInfo(message, context: this);
  void showWarning(String message) =>
      ToastUtils.showWarning(message, context: this);
}
