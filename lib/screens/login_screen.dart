import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes/app_routes.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

enum LoginType { admin, user }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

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
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthService>();
    final error = await auth.login(_emailCtrl.text.trim(), _passwordCtrl.text);
    if (!mounted) return;

    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    // Make sure the selected tab matches the account's role
    if (_loginType == LoginType.admin && !auth.isAdmin) {
      auth.logout();
      setState(
        () => _errorMessage = 'This account is not an admin. Use the User tab.',
      );
      return;
    }
    if (_loginType == LoginType.user && auth.isAdmin) {
      auth.logout();
      setState(() => _errorMessage = 'Admin accounts must sign in from the Admin tab.');
      return;
    }
    // AuthGate switches to the main screen automatically.
  }

  void _fillDemo(LoginType type) {
    setState(() {
      _loginType = type;
      _errorMessage = null;
      if (type == LoginType.admin) {
        _emailCtrl.text = 'admin@honkai.com';
        _passwordCtrl.text = 'Admin123!';
      } else {
        _emailCtrl.text = 'user@honkai.com';
        _passwordCtrl.text = 'User1234!';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final isAdmin = _loginType == LoginType.admin;

    return Scaffold(
      body: StarfieldBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    const _Emblem(),
                    const SizedBox(height: 24),
                    const Text(
                      'HONKAI',
                      style: TextStyle(
                        color: AppTheme.goldLight,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 10,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'STAR RETAIL',
                      textAlign: TextAlign.center,
                      style: AppTheme.display,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'The supply shop for every Trailblazer',
                      style: AppTheme.bodyMedium,
                    ),
                    const SizedBox(height: 28),
                    _RoleSwitch(
                      value: _loginType,
                      onChanged: (t) => setState(() {
                        _loginType = t;
                        _errorMessage = null;
                      }),
                    ),
                    const SizedBox(height: 16),
                    Form(
                      key: _formKey,
                      child: CustomFormCard(
                        title: isAdmin ? 'ADMIN SIGN IN' : 'SIGN IN',
                        subtitle: isAdmin
                            ? 'Manage the Astral Express supply depot'
                            : 'Welcome back, Trailblazer',
                        errorMessage: _errorMessage,
                        onSubmit: _handleLogin,
                        submitText: 'START THE JOURNEY',
                        submitIcon: Icons.train_rounded,
                        isLoading: auth.isLoading,
                        children: [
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
                            hint: '••••••••',
                            controller: _passwordCtrl,
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _handleLogin(),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Password is required';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _DemoCredentials(onPick: _fillDemo),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () => NavigationHelper.goToRegister(context),
                      child: RichText(
                        text: const TextSpan(
                          text: "Don't have an account?  ",
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 14,
                          ),
                          children: [
                            TextSpan(
                              text: 'Sign up now',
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
      ),
    );
  }
}

/// Round emblem with a slowly rotating orbit ring.
class _Emblem extends StatefulWidget {
  const _Emblem();

  @override
  State<_Emblem> createState() => _EmblemState();
}

class _EmblemState extends State<_Emblem> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotationTransition(
            turns: _ctrl,
            child: CustomPaint(
              size: const Size(112, 112),
              painter: _OrbitPainter(),
            ),
          ),
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [Color(0xFF2A3560), AppTheme.bgNavy],
              ),
              border: Border.all(color: AppTheme.gold, width: 1.2),
              boxShadow: [AppTheme.glow(AppTheme.gold, alpha: 0.4, blur: 24)],
            ),
            child: const Icon(
              Icons.train_rounded,
              color: AppTheme.goldLight,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppTheme.gold.withValues(alpha: 0.45);
    // Dashed circle
    const segments = 36;
    for (var i = 0; i < segments; i += 2) {
      final a = i * 2 * math.pi / segments;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        a,
        math.pi / segments,
        false,
        p,
      );
    }
    // Four diamond points on the orbit
    final fill = Paint()..color = AppTheme.goldLight;
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      final o = c + Offset(math.cos(a) * r, math.sin(a) * r);
      final path = Path()
        ..moveTo(o.dx, o.dy - 4)
        ..lineTo(o.dx + 3, o.dy)
        ..lineTo(o.dx, o.dy + 4)
        ..lineTo(o.dx - 3, o.dy)
        ..close();
      canvas.drawPath(path, fill);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoleSwitch extends StatelessWidget {
  final LoginType value;
  final ValueChanged<LoginType> onChanged;

  const _RoleSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget tab(LoginType t, String label, IconData icon) {
      final selected = value == t;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(t),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 44,
            decoration: ShapeDecoration(
              gradient: selected ? AppTheme.creamGradient : null,
              shape: const StadiumBorder(),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: selected ? AppTheme.ink : AppTheme.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? AppTheme.ink : AppTheme.textSecondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const ShapeDecoration(
        color: Color(0x66080C18),
        shape: StadiumBorder(side: BorderSide(color: AppTheme.cardBorder)),
      ),
      child: Row(
        children: [
          tab(LoginType.user, 'USER', Icons.person_rounded),
          tab(LoginType.admin, 'ADMIN', Icons.admin_panel_settings_rounded),
        ],
      ),
    );
  }
}

class _DemoCredentials extends StatelessWidget {
  final ValueChanged<LoginType> onPick;

  const _DemoCredentials({required this.onPick});

  @override
  Widget build(BuildContext context) {
    Widget row(LoginType t, String role, String email, String pw) {
      return InkWell(
        onTap: () => onPick(t),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                child: Text(role, style: AppTheme.caption),
              ),
              Expanded(
                child: Text(
                  '$email  ·  $pw',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const Icon(
                Icons.touch_app_rounded,
                size: 15,
                color: AppTheme.gold,
              ),
            ],
          ),
        ),
      );
    }

    return HsrPanel(
      cut: 10,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      gradient: const LinearGradient(
        colors: [Color(0x99121A2E), Color(0x99121A2E)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('DEMO ACCOUNTS · tap to fill', style: AppTheme.eyebrow),
          const SizedBox(height: 6),
          row(LoginType.admin, 'Admin', 'admin@honkai.com', 'Admin123!'),
          row(LoginType.user, 'User', 'user@honkai.com', 'User1234!'),
        ],
      ),
    );
  }
}
