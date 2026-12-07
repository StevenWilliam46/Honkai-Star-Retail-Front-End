import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../routes/app_routes.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'home_screen.dart';
import 'purchase_screen.dart' show formatDate;

/// Orders needed per Trailblaze Level.
const int _ordersPerLevel = 2;

/// Same price tiers as [Resource.rarity], for items inside past orders.
int _rarityOf(double price) => price >= 250000 ? 5 : (price >= 50000 ? 4 : 3);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    final orderService = context.watch<OrderService>();
    if (user == null) return const SizedBox.shrink();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppTheme.gold,
        backgroundColor: AppTheme.panelHi,
        onRefresh: () async {
          await orderService.fetch();
          if (user.isAdmin) await orderService.fetchStats();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            PageTitle(
              eyebrow: 'Profile',
              title: 'Passenger Card',
              trailing: HsrIconButton(
                icon: Icons.edit_rounded,
                tooltip: 'Edit name',
                onTap: () => _editName(context, user.name),
              ),
            ),
            const SizedBox(height: 20),
            if (user.isAdmin)
              ..._adminSections(context, user, orderService)
            else
              ..._userSections(context, user, orderService.orders),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Account Details'),
            const SizedBox(height: 12),
            _AccountDetails(user: user),
            const SizedBox(height: 28),
            GradientButton(
              text: 'LOG OUT',
              icon: Icons.logout_rounded,
              style: HsrButtonStyle.danger,
              onPressed: () => _confirmLogout(context),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'HONKAI STAR RETAIL  ·  ASTRAL EXPRESS SUPPLY DEPOT',
                style: AppTheme.caption.copyWith(letterSpacing: 1.5),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  //  Trailblazer (regular user)
  // -------------------------------------------------------------------
  List<Widget> _userSections(
    BuildContext context,
    User user,
    List<Order> orders,
  ) {
    final active = orders
        .where((o) => o.status != OrderStatus.cancelled)
        .toList();
    final spent = active.fold<double>(0, (s, o) => s + o.total);
    final itemsBought = active.fold<int>(0, (s, o) => s + o.itemCount);
    final level = 1 + active.length ~/ _ordersPerLevel;
    final progress = (active.length % _ordersPerLevel) / _ordersPerLevel;
    final toNext = _ordersPerLevel - active.length % _ordersPerLevel;

    final recent = [...orders]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // Collection: every item ever received, with the total quantity.
    final collection = <String, ({OrderItem item, int qty})>{};
    for (final o in active) {
      for (final it in o.items) {
        final prev = collection[it.resourceId];
        collection[it.resourceId] = (
          item: prev?.item ?? it,
          qty: (prev?.qty ?? 0) + it.quantity,
        );
      }
    }
    final owned = collection.values.toList()
      ..sort((a, b) => b.item.price.compareTo(a.item.price));

    return [
      _PassengerCard(
        user: user,
        level: level,
        footer: _LevelProgress(
          level: level,
          progress: progress,
          toNext: toNext,
        ),
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          _StatTile(
            icon: Icons.receipt_long_rounded,
            label: 'Orders',
            value: '${active.length}',
            color: AppTheme.info,
          ),
          const SizedBox(width: 10),
          _StatTile(
            icon: Icons.inventory_2_rounded,
            label: 'Items',
            value: '$itemsBought',
            color: AppTheme.rarity4,
          ),
          const SizedBox(width: 10),
          _StatTile(
            icon: Icons.toll_rounded,
            label: 'Spent',
            value: _compactRupiah(spent),
            color: AppTheme.rarity5,
          ),
        ],
      ),
      const SizedBox(height: 24),
      SectionHeader(
        title: 'Collection',
        subtitle: owned.isEmpty
            ? 'Items you buy will appear here'
            : '${owned.length} different items obtained',
      ),
      const SizedBox(height: 12),
      if (owned.isEmpty)
        _EmptyPanel(
          icon: Icons.auto_awesome_rounded,
          message: 'Your collection is empty. Visit the shop to get started.',
          actionLabel: 'GO TO SHOP',
          onAction: () => HomeScreen.switchTab(context, HomeScreen.shopTab),
        )
      else
        SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: owned.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) =>
                _CollectionItem(item: owned[i].item, qty: owned[i].qty),
          ),
        ),
      const SizedBox(height: 24),
      SectionHeader(
        title: 'Recent Orders',
        action: recent.isEmpty
            ? null
            : TextButton(
                onPressed: () =>
                    HomeScreen.switchTab(context, HomeScreen.ordersTab),
                child: const Text('VIEW ALL'),
              ),
      ),
      const SizedBox(height: 12),
      if (recent.isEmpty)
        _EmptyPanel(
          icon: Icons.receipt_long_rounded,
          message: 'No orders yet.',
        )
      else
        for (final o in recent.take(3)) ...[
          _RecentOrderTile(
            order: o,
            onTap: () => HomeScreen.switchTab(context, HomeScreen.ordersTab),
          ),
          const SizedBox(height: 10),
        ],
    ];
  }

  // -------------------------------------------------------------------
  //  Conductor (admin)
  // -------------------------------------------------------------------
  List<Widget> _adminSections(
    BuildContext context,
    User user,
    OrderService orderService,
  ) {
    final stats = orderService.stats;
    final pending = orderService.orders
        .where((o) => o.status == OrderStatus.pending)
        .length;
    return [
      _PassengerCard(user: user),
      const SizedBox(height: 14),
      Row(
        children: [
          _StatTile(
            icon: Icons.inventory_2_rounded,
            label: 'Products',
            value: '${stats?.totalResources ?? '-'}',
            color: AppTheme.info,
          ),
          const SizedBox(width: 10),
          _StatTile(
            icon: Icons.hourglass_top_rounded,
            label: 'Pending',
            value: '$pending',
            color: AppTheme.warning,
          ),
          const SizedBox(width: 10),
          _StatTile(
            icon: Icons.toll_rounded,
            label: 'Revenue',
            value: stats == null ? '-' : _compactRupiah(stats.revenue),
            color: AppTheme.rarity5,
          ),
        ],
      ),
      const SizedBox(height: 14),
      const NoticeBox(
        isError: false,
        message:
            'Admin accounts can manage products and process orders '
            'from the Depot and Orders tabs.',
      ),
    ];
  }

  Future<void> _editName(BuildContext context, String current) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EditNameDialog(initial: current),
    );
    if (saved == true && context.mounted) {
      showHsrSnack(context, 'Name updated');
    }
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

/// 1250000 -> "Rp 1.3M", 349000 -> "Rp 349K", 900 -> "Rp 900"
String _compactRupiah(double v) {
  if (v >= 1000000) return 'Rp ${(v / 1000000).toStringAsFixed(1)}M';
  if (v >= 1000) return 'Rp ${(v / 1000).round()}K';
  return 'Rp ${v.round()}';
}

// =====================================================================
//  PASSENGER CARD
// =====================================================================
class _PassengerCard extends StatelessWidget {
  final User user;
  final int? level;
  final Widget? footer;

  const _PassengerCard({required this.user, this.level, this.footer});

  @override
  Widget build(BuildContext context) {
    final accent = user.isAdmin ? AppTheme.rarity5 : AppTheme.gold;
    return Container(
      decoration: ShapeDecoration(
        shape: AppTheme.chamfer(
          cut: 22,
          side: BorderSide(color: accent.withValues(alpha: 0.55)),
        ),
        shadows: [AppTheme.shadowMd, AppTheme.glow(accent, alpha: 0.18)],
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: AppTheme.chamfer(cut: 22)),
        child: Stack(
          children: [
            // Card background: deep navy with a gold glow and orbit lines
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(AppTheme.bgIndigo, accent, 0.12)!,
                      AppTheme.panelSolid,
                      AppTheme.bgDeep,
                    ],
                    stops: const [0, 0.55, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              right: -60,
              top: -70,
              child: _OrbitRings(color: accent),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'ASTRAL EXPRESS · PASSENGER',
                        style: AppTheme.eyebrow.copyWith(
                          fontSize: 9.5,
                          color: accent.withValues(alpha: 0.85),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.train_rounded,
                        size: 16,
                        color: accent.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _Avatar(name: user.name, level: level, color: accent),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.headingMedium.copyWith(
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _RoleBadge(isAdmin: user.isAdmin),
                            const SizedBox(height: 10),
                            _IdChip(id: user.id),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: 18),
                    const OrnamentDivider(),
                    const SizedBox(height: 14),
                    footer!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrbitRings extends StatelessWidget {
  final Color color;

  const _OrbitRings({required this.color});

  @override
  Widget build(BuildContext context) {
    Widget ring(double size, double alpha) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: alpha)),
      ),
    );
    return IgnorePointer(
      child: SizedBox(
        width: 220,
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [color.withValues(alpha: 0.18), Colors.transparent],
                ),
              ),
            ),
            ring(220, 0.10),
            ring(160, 0.16),
            ring(100, 0.22),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  final int? level;
  final Color color;

  const _Avatar({required this.name, required this.color, this.level});

  @override
  Widget build(BuildContext context) {
    final initials = name
        .split(' ')
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
    return SizedBox(
      width: 88,
      height: 96,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            width: 88,
            height: 88,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [
                  AppTheme.goldLight,
                  AppTheme.goldDark,
                  color,
                  AppTheme.goldLight,
                ],
              ),
              boxShadow: [AppTheme.glow(color, alpha: 0.4)],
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
          ),
          if (level != null)
            Positioned(
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                decoration: ShapeDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: AppTheme.chamfer(
                    cut: 5,
                    side: const BorderSide(color: AppTheme.bgDeep, width: 1.5),
                  ),
                ),
                child: Text(
                  'LV $level',
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
        ],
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAdmin ? Icons.shield_rounded : Icons.explore_rounded,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            isAdmin ? 'CONDUCTOR · ADMIN' : 'TRAILBLAZER',
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Passenger ID with a tap-to-copy action.
class _IdChip extends StatelessWidget {
  final String id;

  const _IdChip({required this.id});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.25),
      shape: const StadiumBorder(side: BorderSide(color: AppTheme.lineSoft)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: id));
          if (context.mounted) showHsrSnack(context, 'Passenger ID copied');
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('ID ', style: AppTheme.caption),
              Flexible(
                child: Text(
                  id.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.copy_rounded,
                size: 12,
                color: AppTheme.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelProgress extends StatelessWidget {
  final int level;
  final double progress;
  final int toNext;

  const _LevelProgress({
    required this.level,
    required this.progress,
    required this.toNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'TRAILBLAZE EXP',
              style: AppTheme.caption.copyWith(
                letterSpacing: 1.5,
                color: AppTheme.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              '$toNext more order${toNext == 1 ? '' : 's'} to LV ${level + 1}',
              style: AppTheme.caption,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 8,
          decoration: ShapeDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            shape: const StadiumBorder(
              side: BorderSide(color: AppTheme.lineSoft),
            ),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => FractionallySizedBox(
                // Always show a sliver of gold so the bar never looks empty.
                widthFactor: v.clamp(0.04, 1.0),
                child: Container(
                  decoration: ShapeDecoration(
                    gradient: AppTheme.primaryGradient,
                    shape: const StadiumBorder(),
                    shadows: [AppTheme.glow(AppTheme.gold, alpha: 0.5, blur: 8)],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// =====================================================================
//  STATS, COLLECTION, ORDERS
// =====================================================================
class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: HsrPanel(
        cut: 10,
        borderColor: color.withValues(alpha: 0.35),
        padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.14),
                border: Border.all(color: color.withValues(alpha: 0.45)),
              ),
              child: Icon(icon, size: 15, color: color),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label.toUpperCase(),
              style: AppTheme.caption.copyWith(letterSpacing: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionItem extends StatelessWidget {
  final OrderItem item;
  final int qty;

  const _CollectionItem({required this.item, required this.qty});

  @override
  Widget build(BuildContext context) {
    final stars = _rarityOf(item.price);
    final (light, deep) = AppTheme.rarityColors(stars);
    return Tooltip(
      message: '${item.name} ×$qty',
      child: Container(
        width: 96,
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [deep.withValues(alpha: 0.6), AppTheme.panelSolid],
          ),
          shape: AppTheme.chamfer(
            cut: 10,
            side: BorderSide(color: light.withValues(alpha: 0.5)),
          ),
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: AppTheme.chamfer(cut: 10)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetImage(url: item.image, type: item.type, glow: light),
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        color: Colors.black.withValues(alpha: 0.6),
                        child: Text(
                          '×$qty',
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 2, color: light),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 5, 6, 6),
                child: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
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

class _RecentOrderTile extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;

  const _RecentOrderTile({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final first = order.items.isEmpty ? null : order.items.first;
    final more = order.items.length - 1;
    final light = first == null
        ? AppTheme.gold
        : AppTheme.rarityColors(_rarityOf(first.price)).$1;

    return GestureDetector(
      onTap: onTap,
      child: HsrPanel(
        cut: 10,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipPath(
              clipper: ShapeBorderClipper(shape: AppTheme.chamfer(cut: 8)),
              child: NetImage(
                url: first?.image ?? '',
                type: first?.type,
                glow: light,
                width: 52,
                height: 52,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    first == null
                        ? 'Order'
                        : more > 0
                        ? '${first.name} +$more more'
                        : first.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${formatDate(order.createdAt)}  ·  ${order.itemCount} item${order.itemCount == 1 ? '' : 's'}',
                    style: AppTheme.caption,
                  ),
                  const SizedBox(height: 6),
                  StatusBadge(status: order.status),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatRupiah(order.total),
                  style: const TextStyle(
                    color: AppTheme.goldLight,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppTheme.textMuted,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyPanel({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return HsrPanel(
      cut: 10,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.gold.withValues(alpha: 0.6), size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: AppTheme.bodySmall)),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

// =====================================================================
//  ACCOUNT DETAILS
// =====================================================================
class _AccountDetails extends StatelessWidget {
  final User user;

  const _AccountDetails({required this.user});

  @override
  Widget build(BuildContext context) {
    return HsrPanel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.person_outline_rounded,
            label: 'Display name',
            value: user.name,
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
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.gold.withValues(alpha: 0.1),
            ),
            child: Icon(icon, size: 16, color: AppTheme.gold),
          ),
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

// =====================================================================
//  EDIT NAME DIALOG
// =====================================================================
class _EditNameDialog extends StatefulWidget {
  final String initial;

  const _EditNameDialog({required this.initial});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final _ctrl = TextEditingController(text: widget.initial);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _ctrl.text.trim();
    if (name.length < 3) {
      setState(() => _error = 'Name must be at least 3 characters.');
      return;
    }
    if (name == widget.initial) {
      Navigator.pop(context, false);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final err = await context.read<AuthService>().updateName(name);
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _saving = false;
        _error = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit display name'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        maxLength: 40,
        enabled: !_saving,
        cursorColor: AppTheme.gold,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: 'Name',
          prefixIcon: const Icon(Icons.person_outline_rounded),
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('CANCEL'),
        ),
        TextButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('SAVE'),
        ),
      ],
    );
  }
}
