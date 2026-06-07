import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _isRegister = false;
  bool _enable2FA = false;
  String _statusMessage = '';
  bool _isError = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final authService = context.read<AuthService>();
    final username = _usernameController.text;
    final password = _passwordController.text;
    if (_isRegister && _confirmController.text != password) {
      setState(() {
        _statusMessage = 'كلمة المرور وتأكيدها غير متطابقتين.';
      });
      return;
    }

    String? error;
    if (_isRegister) {
      error = await authService.register(username, password);
    } else {
      error = await authService.login(username, password);
    }

    setState(() {
      _statusMessage = error ?? 'مرحباً ${authService.currentUser?.username}!';
      _isError = error != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Image.asset(
                    'assets/chatgpt_image_7.png',
                    height: 140,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 20),
                Text('رسأل', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('تطبيق الدردشة الذكي مع نظام الستريك والتواصّل اليومي.', style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 24),
                TextField(
                  controller: _usernameController,
                  decoration: const InputDecoration(labelText: 'اسم المستخدم', prefixIcon: Icon(Icons.person)),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'كلمة المرور', prefixIcon: Icon(Icons.lock)),
                  obscureText: true,
                ),
                if (_isRegister) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: _confirmController,
                    decoration: const InputDecoration(labelText: 'تأكيد كلمة المرور', prefixIcon: Icon(Icons.lock_outline)),
                    obscureText: true,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Switch(value: _enable2FA, onChanged: (value) => setState(() => _enable2FA = value)),
                      const Text('تفعيل 2FA (اختياري)'),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.tonal(
                  onPressed: authService.isLoading ? null : _submit,
                  child: Text(_isRegister ? 'تسجيل جديد' : 'تسجيل الدخول'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => setState(() {
                    _isRegister = !_isRegister;
                    _statusMessage = '';
                  }),
                  child: Text(_isRegister ? 'لديك حساب بالفعل؟ تسجيل الدخول' : 'لا تملك حساباً؟ سجل الآن'),
                ),
                const SizedBox(height: 12),
                if (authService.isLoading) const LinearProgressIndicator(),
                if (_statusMessage.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    _statusMessage,
                    style: TextStyle(
                      color: _isError ? Theme.of(context).colorScheme.error : Colors.green,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color errorColor(BuildContext context) => Theme.of(context).colorScheme.error;
}
