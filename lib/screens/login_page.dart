import 'package:flutter/material.dart';

import '../app_state.dart';
import '../constants.dart';
import '../widgets/common.dart';
import 'forgot_password_page.dart';
import 'home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _hidden = true;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final error = await appState.login(_emailCtrl.text, _passCtrl.text);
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgorund,
      appBar: AppBar(backgroundColor: maroon, foregroundColor: white),
      body: PageBody(
        padding: const EdgeInsets.all(30),
        children: [
          const SizedBox(height: 30),
          Text(
            'Login here',
            style: h1.copyWith(fontSize: 44),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          const Text(
            'Welcome back!',
            style: TextStyle(fontSize: 20),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 50),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: fieldDecoration('Email / Student ID', Icons.email),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _passCtrl,
            obscureText: _hidden,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: fieldDecoration(
              'Password',
              Icons.lock,
              suffix: IconButton(
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
              ),
            ),
          ),
          ErrorBox(_error),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
              ),
              child: Text(
                'Forgot your password?',
                style: h2.copyWith(fontSize: 15, fontWeight: FontWeight.normal),
              ),
            ),
          ),
          const SizedBox(height: 30),
          PrimaryButton(label: 'Sign In', onPressed: _submit),
          const SizedBox(height: 30),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const RegisterPage()),
              ),
              child: Text(
                'Create new account',
                style: h2.copyWith(fontSize: 18, fontWeight: FontWeight.normal),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
