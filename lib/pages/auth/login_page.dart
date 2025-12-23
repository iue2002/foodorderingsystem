import 'package:flutter/cupertino.dart';
import '../../services/api.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _userCtrl = TextEditingController();
  final TextEditingController _pwdCtrl = TextEditingController();
  bool _loading = false;

  void _login() async {
    final u = _userCtrl.text.trim();
    final p = _pwdCtrl.text;
    if (u.isEmpty || p.isEmpty) return;
    setState(() {
      _loading = true;
    });
    try {
      final r = await ApiService.login(u, p);
      if (!mounted) return;
      if (r.data != null && r.data['ok'] == true) {
        // store token later; simple flow for now
        Navigator.of(context).pop();
      } else {
        showCupertinoDialog(
          context: context,
          builder: (_) => CupertinoAlertDialog(
            title: const Text('登录失败'),
            content: Text(r.data.toString()),
            actions: [
              CupertinoDialogAction(
                child: const Text('OK'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      showCupertinoDialog(
        context: context,
        builder: (_) => CupertinoAlertDialog(
          title: const Text('错误'),
          content: Text(e.toString()),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text('登录')),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const SizedBox(height: 24),
              CupertinoTextField(controller: _userCtrl, placeholder: '用户名'),
              const SizedBox(height: 12),
              CupertinoTextField(
                controller: _pwdCtrl,
                placeholder: '密码',
                obscureText: true,
              ),
              const SizedBox(height: 24),
              CupertinoButton.filled(
                onPressed: _loading ? null : _login,
                child: _loading
                    ? const CupertinoActivityIndicator()
                    : const Text('登录'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
