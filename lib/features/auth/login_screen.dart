import 'package:flutter/material.dart';

import '../../app/demo_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'student@umt.edu.vn');
  final _passwordController = TextEditingController(text: '123456');
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = DemoScope.of(context).store;

    return Scaffold(
      body: AppBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Container(
              padding: const EdgeInsets.fromLTRB(26, 24, 26, 18),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppTitle('Log in', size: 22),
                  const SizedBox(height: 28),
                  _buildField(
                    controller: _emailController,
                    hintText: 'Email',
                    icon: Icons.person,
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    controller: _passwordController,
                    hintText: 'Mật khẩu',
                    icon: _obscure ? Icons.visibility_off : Icons.visibility,
                    obscureText: _obscure,
                    onIconPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  const SizedBox(height: 22),
                  PrimaryPillButton(
                    text: 'Đăng nhập',
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primary,
                    onPressed: store.login,
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Quên mật khẩu?',
                      style: TextStyle(color: Color(0xFF6A84D8)),
                    ),
                  ),
                  const Text(
                    "Don't have an account? Register",
                    style: TextStyle(color: Color(0xFF6A84D8)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    VoidCallback? onIconPressed,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: Colors.white,
        suffixIcon: IconButton(
          onPressed: onIconPressed,
          icon: Icon(icon, color: Colors.black87),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
