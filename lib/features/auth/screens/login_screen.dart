import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/glass_panel.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthController>();
    if (auth.isBusy) return;
    final ok = await auth.signIn(_username.text, _password.text);
    if (!mounted) return;
    if (ok) {
      final name = auth.user?.name ?? 'Faculty';
      AppToast.success(context, 'Welcome back, $name!');
    } else {
      AppToast.error(context, auth.error ?? 'Sign-in failed. Check credentials.');
    }
  }

  InputDecoration _decoration(String hint, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.white70),
      suffixIcon: suffix,
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white60),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.08),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthController, bool>((a) => a.isBusy);
    return GlassPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.3),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/Logo.png',
              height: 85,
              width: 85,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.calendar_month_rounded,
                size: 64,
                color: AppColors.gold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            AppStrings.collegeName,
            style: TextStyle(
                color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          const Text(
            AppStrings.portalName,
            style: TextStyle(color: Colors.white70, fontSize: 13, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 25),
          TextField(
            controller: _username,
            textInputAction: TextInputAction.next,
            style: const TextStyle(color: Colors.white),
            decoration: _decoration('Faculty ID / Username', Icons.badge_rounded),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _password,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            style: const TextStyle(color: Colors.white),
            decoration: _decoration(
              'Account Password',
              Icons.password_rounded,
              suffix: IconButton(
                tooltip: _obscure ? 'Show password' : 'Hide password',
                icon: Icon(_obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                    color: Colors.white70),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.blue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 3,
              ),
              onPressed: busy ? null : _submit,
              child: busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.blue),
                    )
                  : const Text(
                      'AUTHENTICATE PORTAL',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.8),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
