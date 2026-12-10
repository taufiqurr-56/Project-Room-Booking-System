import 'package:flutter/material.dart';

import '../app_state.dart';
import '../constants.dart';
import '../widgets/common.dart';
import 'home_page.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameCtrl = TextEditingController();
  final _idCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _hidden = true;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _idCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final error = await appState.register(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      studentId: _idCtrl.text,
      password: _passCtrl.text,
      confirmPassword: _confirmCtrl.text,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
      (route) => false,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Account created. Welcome!')),
    );
  }

  Widget _eye() => IconButton(
    onPressed: () => setState(() => _hidden = !_hidden),
    icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgorund,
      appBar: AppBar(backgroundColor: maroon, foregroundColor: white),
      body: PageBody(
        padding: const EdgeInsets.all(30),
        children: [
          const SizedBox(height: 20),
          Text(
            'Create Account',
            style: h1.copyWith(fontSize: 44),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          const Text(
            'Create an account now so you can start booking a classroom',
            style: TextStyle(fontSize: 18),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          TextField(
            controller: _nameCtrl,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            decoration: fieldDecoration('Full name', Icons.person),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _idCtrl,
            textInputAction: TextInputAction.next,
            decoration: fieldDecoration(
              'Student / Staff ID (optional)',
              Icons.badge,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: fieldDecoration('Email', Icons.email),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _passCtrl,
            obscureText: _hidden,
            textInputAction: TextInputAction.next,
            decoration: fieldDecoration(
              'Password (min. 6 characters)',
              Icons.lock,
              suffix: _eye(),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _confirmCtrl,
            obscureText: _hidden,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: fieldDecoration(
              'Confirm Password',
              Icons.lock,
              suffix: _eye(),
            ),
          ),
          ErrorBox(_error),
          const SizedBox(height: 30),
          PrimaryButton(label: 'Sign Up', onPressed: _submit),
          const SizedBox(height: 30),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              ),
              child: Text(
                'Already have an account',
                style: h2.copyWith(fontSize: 18, fontWeight: FontWeight.normal),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
