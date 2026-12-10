import 'package:flutter/material.dart';

import '../app_state.dart';
import '../constants.dart';
import '../widgets/common.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _hidden = true;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final error = await appState.resetPassword(
      _emailCtrl.text,
      _passCtrl.text,
      _confirmCtrl.text,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password updated. Please sign in with your new one.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgorund,
      appBar: AppBar(
        backgroundColor: maroon,
        foregroundColor: white,
        title: const Text('Reset password'),
      ),
      body: PageBody(
        padding: const EdgeInsets.all(30),
        children: [
          const SizedBox(height: 20),
          const Text(
            'Enter the email you registered with and choose a new password.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 30),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: fieldDecoration('Email', Icons.email),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _passCtrl,
            obscureText: _hidden,
            decoration: fieldDecoration(
              'New password',
              Icons.lock,
              suffix: IconButton(
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _confirmCtrl,
            obscureText: _hidden,
            onSubmitted: (_) => _submit(),
            decoration: fieldDecoration('Confirm new password', Icons.lock),
          ),
          ErrorBox(_error),
          const SizedBox(height: 30),
          PrimaryButton(label: 'Save new password', onPressed: _submit),
        ],
      ),
    );
  }
}
