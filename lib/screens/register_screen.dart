import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes/app_routes.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final error = await context.read<AuthService>().register(
      _nameCtrl.text.trim(),
      _emailCtrl.text.trim(),
      _passwordCtrl.text,
    );
    if (!mounted) return;

    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }
    showHsrSnack(context, 'Account created. Welcome aboard, Trailblazer!');
    NavigationHelper.goToRoot(context);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    return Scaffold(
      body: StarfieldBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    HsrIconButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        children: [
                          const Text('ALL ABOARD', style: AppTheme.eyebrow),
                          const SizedBox(height: 8),
                          const Text(
                            'Create Account',
                            style: AppTheme.headingLarge,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Sign up to start shopping for journey supplies.',
                            style: AppTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          Form(
                            key: _formKey,
                            child: CustomFormCard(
                              title: 'REGISTER',
                              subtitle: 'New passenger details',
                              errorMessage: _errorMessage,
                              onSubmit: _handleRegister,
                              submitText: 'CREATE ACCOUNT',
                              submitIcon: Icons.person_add_alt_1_rounded,
                              isLoading: auth.isLoading,
                              children: [
                                CustomTextField(
                                  label: 'Full Name',
                                  hint: 'Your name',
                                  controller: _nameCtrl,
                                  prefixIcon: Icons.person_outline_rounded,
                                  textInputAction: TextInputAction.next,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Name is required';
                                    }
                                    if (v.trim().length < 3) {
                                      return 'Name must be at least 3 characters';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  label: 'Email',
                                  hint: 'name@email.com',
                                  controller: _emailCtrl,
                                  prefixIcon: Icons.alternate_email_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Email is required';
                                    }
                                    if (!RegExp(
                                      r'^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$',
                                    ).hasMatch(v.trim())) {
                                      return 'Invalid email format';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  label: 'Password',
                                  hint:
                                      'Min. 8 chars, an uppercase letter & a number',
                                  controller: _passwordCtrl,
                                  prefixIcon: Icons.lock_outline_rounded,
                                  obscureText: true,
                                  textInputAction: TextInputAction.next,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Password is required';
                                    }
                                    if (v.length < 8) {
                                      return 'Password must be at least 8 characters';
                                    }
                                    if (!RegExp(r'[A-Z]').hasMatch(v) ||
                                        !RegExp(r'[0-9]').hasMatch(v)) {
                                      return 'Must include an uppercase letter and a number';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                CustomTextField(
                                  label: 'Confirm Password',
                                  hint: 'Repeat password',
                                  controller: _confirmPasswordCtrl,
                                  prefixIcon: Icons.lock_reset_rounded,
                                  obscureText: true,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _handleRegister(),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Confirmation is required';
                                    }
                                    if (v != _passwordCtrl.text) {
                                      return 'Passwords do not match';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: RichText(
                              text: const TextSpan(
                                text: 'Already have an account?  ',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 14,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Sign in here',
                                    style: TextStyle(
                                      color: AppTheme.goldLight,
                                      fontWeight: FontWeight.w700,
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppTheme.gold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
