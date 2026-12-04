import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../widgets/auth_text_field.dart';
import 'register.dart';
import '../widgets/app_message.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Enter your email';
    }

    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(email)) {
      return 'Enter a valid email address';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your password';
    }

    return null;
  }

 Future<void> _submitLoginForm() async {
  final authController = context.read<AuthController>();

  if (authController.isBusy || !_formKey.currentState!.validate()) {
    return;
  }

  FocusScope.of(context).unfocus();

  final errorMessage = await authController.signIn(
    email: _emailController.text.trim(),
    password: _passwordController.text,
  );

  if (errorMessage == null) {
    showAppMessage('Signed in successfully.');
  } else if (mounted) {
    showAppMessage(errorMessage, isError: true);
  }
}

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 130,
                    height: 105,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'GymTrack',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFE5B849),
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Personal gym workout tracker',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF9E9E9E)),
                ),
                const SizedBox(height: 56),
                const Text(
                  'Welcome back',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Sign in to your account',
                  style: TextStyle(color: Color(0xFF9E9E9E)),
                ),
                const SizedBox(height: 24),
                AuthTextField(
                  label: 'Email',
                  hint: 'Enter your email',
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                  validator: _validateEmail,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Password',
                  hint: 'Enter your password',
                  obscureText: true,
                  controller: _passwordController,
                  validator: _validatePassword,
                ),
                const SizedBox(height: 26),
                ElevatedButton(
                  onPressed: authController.isBusy ? null : _submitLoginForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE5B849),
                    foregroundColor: Colors.black,
                    minimumSize: const Size(0, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    authController.isSigningIn ? 'Signing in...' : 'Login',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'New to GymTrack?',
                      style: TextStyle(color: Color(0xFF9E9E9E)),
                    ),
                    TextButton(
                      onPressed: authController.isBusy
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RegisterScreen(),
                                ),
                              );
                            },
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFE5B849),
                      ),
                      child: const Text('Register'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
