import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/app_store.dart';
import '../../../core/theme/app_theme.dart';

class FizooLogo extends StatelessWidget {
  final double fontSize;
  const FizooLogo({super.key, this.fontSize = 44});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.maroon,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text('Fizoo',
            style: serif(fontSize, color: AppColors.gold, weight: FontWeight.w600)),
      );
}

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});
  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _login = true;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  String? _error;
  String? _info;

  @override
  void dispose() {
    _name.dispose(); _email.dispose(); _password.dispose(); _phone.dispose();
    super.dispose();
  }

  void _submit() {
    final store = ref.read(appStoreProvider.notifier);
    String? err;
    if (_login) {
      err = store.login(_email.text, _password.text);
    } else {
      if (_name.text.trim().isEmpty) err = 'Please enter your name.';
      err ??= _password.text.length < 6
          ? 'Password must be at least 6 characters.'
          : store.signUp(_name.text.trim(), _email.text, _password.text, _phone.text.trim());
    }
    setState(() { _error = err; _info = null; });
    if (err == null && mounted) Navigator.pop(context);
  }

  void _forgot() {
    final err = ref.read(appStoreProvider.notifier).forgotPassword(_email.text);
    setState(() {
      _error = err;
      _info = err == null
          ? 'Password reset link will be sent to your email (active once Firebase is connected). For demo accounts, ask admin to reset.'
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_login ? 'Login' : 'Create Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: FizooLogo()),
            const SizedBox(height: 28),
            if (!_login) ...[
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Full name')),
              const SizedBox(height: 14),
              TextField(controller: _phone, keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Mobile number')),
              const SizedBox(height: 14),
            ],
            TextField(controller: _email, keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 14),
            TextField(controller: _password, obscureText: true,
                decoration: const InputDecoration(labelText: 'Password')),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            if (_info != null) ...[
              const SizedBox(height: 14),
              Text(_info!, style: const TextStyle(color: AppColors.maroon)),
            ],
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _submit,
              child: Text(_login ? 'Login' : 'Sign Up'),
            ),
            if (_login)
              TextButton(onPressed: _forgot, child: const Text('Forgot password?')),
            TextButton(
              onPressed: () => setState(() { _login = !_login; _error = null; }),
              child: Text(_login
                  ? 'New to Fizoo? Create account'
                  : 'Already have an account? Login'),
            ),
          ],
        ),
      ),
    );
  }
}
