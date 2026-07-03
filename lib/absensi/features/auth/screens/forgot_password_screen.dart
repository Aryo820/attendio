import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/validators.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../di.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/status_views.dart';

/// Layar minta OTP via email (lupa password).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final msg = await getIt<AuthRepository>().forgotPassword(_email.text.trim());
      if (!mounted) return;
      showSnack(context, msg);
      Navigator.of(context)
          .pushNamed(Routes.resetPassword, arguments: _email.text.trim());
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lupa Password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                const Text(
                  'Masukkan email terdaftar. Kami akan mengirim kode OTP untuk '
                  'mereset password Anda.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _email,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Kirim OTP'),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(Routes.resetPassword),
                  child: const Text('Sudah punya OTP?'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
