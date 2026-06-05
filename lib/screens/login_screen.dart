import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';
import '../routes/app_routes.dart';
import 'package:honkai_star_retail/widgets/widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

enum LoginType { admin, user }

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _errorMessage;
  LoginType _loginType = LoginType.user;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      setState(
        () => _errorMessage = 'Please fix the highlighted fields to continue.',
      );
      return;
    }

    final authService = context.read<AuthService>();
    final error = await authService.login(
      _emailCtrl.text.trim(),
      _passwordCtrl.text,
    );

    if (!mounted) return;

    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    final isAdmin = authService.isAdmin;
    if (_loginType == LoginType.admin && !isAdmin) {
      authService.logout();
      setState(
        () => _errorMessage = 'Please use the user login for this account.',
      );
      return;
    }

    if (_loginType == LoginType.user && isAdmin) {
      authService.logout();
      setState(
        () => _errorMessage = 'Please use the admin login for this account.',
      );
      return;
    }

    setState(() => _errorMessage = null);
    if (isAdmin) {
      Navigator.of(context).pushReplacementNamed('/admin-menu');
    } else {
      Navigator.of(context).pushReplacementNamed('/home');
    }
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
                  Icons.shopping_cart_outlined,
                  size: 80,
                  color: AppTheme.accent,
                ),
                const SizedBox(height: 24),
                const Text('Honkai Star Retail', style: AppTheme.headingLarge),
                const SizedBox(height: 12),
                const Text('Welcome Back', style: AppTheme.bodyMedium),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildRoleToggle(LoginType.user, 'User'),
                    const SizedBox(width: 12),
                    _buildRoleToggle(LoginType.admin, 'Admin'),
                  ],
                ),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: CustomFormCard(
                    title: _loginType == LoginType.admin
                        ? 'ADMIN LOGIN'
                        : 'USER LOGIN',
                    subtitle: _loginType == LoginType.admin
                        ? 'Sign in with your admin account'
                        : 'Sign in with your user account',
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
                    onSubmit: _handleLogin,
                    submitText: 'ENTER THE GALAXY',
                    isLoading: authService.isLoading,
                    children: [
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
                            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                          ).hasMatch(value)) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Password',
                        hint: '••••••••',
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
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.secondary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Demo Credentials:',
                        style: TextStyle(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildCredentialRow('Admin:', 'admin@example.com'),
                      _buildCredentialRow('User:', 'user@example.com'),
                      const SizedBox(height: 8),
                      const Text(
                        'Password: any (minimum 6 chars)',
                        style: AppTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => NavigationHelper.goToRegister(context),
                  child: RichText(
                    text: TextSpan(
                      text: "Don't have any account? ",
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                      children: const [
                        TextSpan(
                          text: 'Register account',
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

  Widget _buildRoleToggle(LoginType type, String label) {
    final isSelected = _loginType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _loginType = type;
            _errorMessage = null;
          });
        },
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.accent : AppTheme.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? AppTheme.accent
                  : AppTheme.primary.withOpacity(0.2),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCredentialRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
