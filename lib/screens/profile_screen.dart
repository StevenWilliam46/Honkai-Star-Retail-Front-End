import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes/app_routes.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'purchase_screen.dart' show formatDate;

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    final orders = context.watch<OrderService>().orders;
    if (user == null) return const SizedBox.shrink();

    final active = orders.where((o) => o.status != OrderStatus.cancelled);
    final spent = active.fold<double>(0, (s, o) => s + o.total);
    // Simple "Trailblaze Level": +1 for every 2 active orders
    final level = 1 + active.length ~/ 2;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          const PageTitle(eyebrow: 'Profile', title: 'Passenger Card'),
          const SizedBox(height: 20),
          HsrPanel(
            cut: 22,
            glowColor: AppTheme.gold,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    _Avatar(name: user.name),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name, style: AppTheme.headingMedium),
                          const SizedBox(height: 6),
                          _RoleBadge(isAdmin: user.isAdmin),
                          const SizedBox(height: 8),
                          Text(user.email, style: AppTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                if (!user.isAdmin) ...[
                  const SizedBox(height: 18),
                  const OrnamentDivider(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _Stat(label: 'TRAILBLAZE LV', value: '$level'),
                      _Stat(label: 'ORDERS', value: '${active.length}'),
                      _Stat(
                        label: 'TOTAL SPENT',
                        value: spent >= 1000000
                            ? '${(spent / 1000000).toStringAsFixed(1)}M'
                            : '${(spent / 1000).round()}K',
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Account Details'),
          const SizedBox(height: 12),
          HsrPanel(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.badge_outlined,
                  label: 'Passenger ID',
                  value: user.id,
                ),
                const Divider(height: 1),
                _InfoRow(
                  icon: Icons.alternate_email_rounded,
                  label: 'Email',
                  value: user.email,
                ),
                const Divider(height: 1),
                _InfoRow(
                  icon: Icons.event_rounded,
                  label: 'Joined',
                  value: user.createdAt != null
                      ? formatDate(user.createdAt!).split(',').first
                      : '-',
                ),
                const Divider(height: 1),
                _InfoRow(
                  icon: Icons.dns_rounded,
                  label: 'Server',
                  value: context.read<ApiClient>().baseUrl,
                ),
              ],
            ),
          ),
          if (user.isAdmin) ...[
            const SizedBox(height: 16),
            const NoticeBox(
              isError: false,
              message:
                  'Admin accounts can manage products and process orders '
                  'from the Depot and Orders tabs.',
            ),
          ],
          const SizedBox(height: 28),
          GradientButton(
            text: 'LOG OUT',
            icon: Icons.logout_rounded,
            style: HsrButtonStyle.danger,
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Your cart will be emptied.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('LOG OUT'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) NavigationHelper.logout(context);
  }
}

class _Avatar extends StatelessWidget {
  final String name;

  const _Avatar({required this.name});

  @override
  Widget build(BuildContext context) {
    final initials = name
        .split(' ')
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
    return Container(
      width: 84,
      height: 84,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const SweepGradient(
          colors: [
            AppTheme.goldLight,
            AppTheme.goldDark,
            AppTheme.gold,
            AppTheme.goldLight,
          ],
        ),
        boxShadow: [AppTheme.glow(AppTheme.gold, alpha: 0.35)],
      ),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [Color(0xFF2E3A6B), AppTheme.bgNavy],
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          initials.isEmpty ? '?' : initials,
          style: const TextStyle(
            color: AppTheme.goldLight,
            fontSize: 28,
            fontWeight: FontWeight.w300,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final bool isAdmin;

  const _RoleBadge({required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final color = isAdmin ? AppTheme.rarity5 : AppTheme.rarity4;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: ShapeDecoration(
        color: color.withValues(alpha: 0.15),
        shape: AppTheme.chamfer(
          cut: 5,
          side: BorderSide(color: color.withValues(alpha: 0.7)),
        ),
      ),
      child: Text(
        isAdmin ? 'CONDUCTOR · ADMIN' : 'TRAILBLAZER',
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.goldLight,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTheme.caption.copyWith(letterSpacing: 1.2)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.gold),
          const SizedBox(width: 12),
          Text(label, style: AppTheme.bodyMedium),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
