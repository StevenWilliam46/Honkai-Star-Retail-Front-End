import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';
import '../routes/app_routes.dart';
import 'package:honkai_star_retail/widgets/widgets.dart';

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
    if (!_formKey.currentState!.validate()) {
      setState(
        () => _errorMessage = 'Please fix the highlighted fields to continue.',
      );
      return;
    }

    if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
      setState(() => _errorMessage = 'Passwords do not match.');
      return;
    }

    final authService = context.read<AuthService>();
    final error = await authService.register(
      _nameCtrl.text.trim(),
      _emailCtrl.text.trim(),
      _passwordCtrl.text,
    );

    if (!mounted) return;

    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    setState(() => _errorMessage = null);
    NavigationHelper.goToHome(context);
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.background, Color(0xFF4A1166)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.person_add_alt_1_outlined,
                  size: 80,
                  color: AppTheme.accent,
                ),
                const SizedBox(height: 24),
                const Text('Create Account', style: AppTheme.headingLarge),
                const SizedBox(height: 12),
                const Text(
                  'Register a new account to access the marketplace',
                  style: AppTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: CustomFormCard(
                    title: 'REGISTER',
                    subtitle: 'Join the honkai marketplace',
                    errorMessage: _errorMessage,
                    titleStyle: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                    subtitleStyle: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                    onSubmit: _handleRegister,
                    submitText: 'CREATE ACCOUNT',
                    isLoading: authService.isLoading,
                    children: [
                      CustomTextField(
                        label: 'Full Name',
                        hint: 'Your name',
                        controller: _nameCtrl,
                        prefixIcon: Icons.person_outline_rounded,
                        prefixIconColor: AppTheme.accent,
                        textStyle: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Name is required';
                          }
                          if (value.trim().length < 3) {
                            return 'Name must be at least 3 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Email',
                        hint: 'your@email.com',
                        controller: _emailCtrl,
                        prefixIcon: Icons.alternate_email_rounded,
                        prefixIconColor: AppTheme.accent,
                        keyboardType: TextInputType.emailAddress,
                        textStyle: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Email is required';
                          }
                          if (!RegExp(
                            r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}',
                          ).hasMatch(value)) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Password',
                        hint: 'Enter password',
                        controller: _passwordCtrl,
                        prefixIcon: Icons.lock_outline_rounded,
                        prefixIconColor: AppTheme.accent,
                        obscureText: true,
                        textStyle: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password is required';
                          }
                          if (value.length < 8) {
                            return 'Password must be at least 8 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Confirm Password',
                        hint: 'Confirm password',
                        controller: _confirmPasswordCtrl,
                        prefixIcon: Icons.lock_outline_rounded,
                        prefixIconColor: AppTheme.accent,
                        obscureText: true,
                        textStyle: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Confirmation is required';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => NavigationHelper.goToLogin(context),
                  child: RichText(
                    text: TextSpan(
                      text: 'Already have an account? ',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                      children: const [
                        TextSpan(
                          text: 'Login here',
                          style: TextStyle(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w700,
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
    );
  }
}
