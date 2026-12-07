import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/services.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'home_screen.dart';

/// The user's order history & status (data from the backend).
class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  String? _filter; // null = all

  @override
  Widget build(BuildContext context) {
    final service = context.watch<OrderService>();
    final orders = _filter == null
        ? service.orders
        : service.orders.where((o) => o.status == _filter).toList();

    int count(String s) => service.orders.where((o) => o.status == s).length;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppTheme.gold,
        backgroundColor: AppTheme.panelHi,
        onRefresh: service.fetch,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            const PageTitle(eyebrow: 'Orders', title: 'Journey Log'),
            const SizedBox(height: 18),
            Row(
              children: [
                _StatusCounter(
                  label: 'Pending',
                  value: count(OrderStatus.pending),
                  color: orderStatusColor(OrderStatus.pending),
                ),
                const SizedBox(width: 10),
                _StatusCounter(
                  label: 'Processing',
                  value: count(OrderStatus.processing),
                  color: orderStatusColor(OrderStatus.processing),
                ),
                const SizedBox(width: 10),
                _StatusCounter(
                  label: 'Completed',
                  value: count(OrderStatus.completed),
                  color: orderStatusColor(OrderStatus.completed),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  TypeFilterChip(
                    label: 'All',
                    isSelected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  for (final s in const [
                    OrderStatus.pending,
                    OrderStatus.processing,
                    OrderStatus.completed,
                    OrderStatus.cancelled,
                  ]) ...[
                    const SizedBox(width: 8),
                    TypeFilterChip(
                      label: OrderStatus.label(s),
                      isSelected: _filter == s,
                      onTap: () => setState(() => _filter = s),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (service.error != null)
              NoticeBox(message: service.error!, onRetry: service.fetch)
            else if (service.isLoading && service.orders.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (orders.isEmpty)
              EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No orders yet',
                message: 'Orders you check out will appear here.',
                action: SizedBox(
                  width: 200,
                  child: GradientButton(
                    text: 'SHOP NOW',
                    icon: Icons.storefront_rounded,
                    onPressed: () =>
                        HomeScreen.switchTab(context, HomeScreen.shopTab),
                  ),
                ),
              )
            else
              for (final o in orders) ...[
                OrderCard(
                  order: o,
                  trailing: o.status == OrderStatus.pending
                      ? TextButton(
                          onPressed: () => _cancel(o),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.error,
                          ),
                          child: const Text('CANCEL ORDER'),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }

  Future<void> _cancel(Order o) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel this order?'),
        content: Text(
          'Order ${o.id} will be cancelled and its stock restored.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('NO'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('YES, CANCEL'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final err = await context.read<OrderService>().cancel(o.id);
    if (!mounted) return;
    context.read<ResourceService>().fetch();
    showHsrSnack(context, err ?? 'Order cancelled', error: err != null);
  }
}

class _StatusCounter extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatusCounter({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: HsrPanel(
        cut: 10,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        borderColor: color.withValues(alpha: 0.35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$value',
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(label, style: AppTheme.caption),
          ],
        ),
      ),
    );
  }
}

String formatDate(DateTime d) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final l = d.toLocal();
  final hh = l.hour.toString().padLeft(2, '0');
  final mm = l.minute.toString().padLeft(2, '0');
  return '${l.day} ${months[l.month - 1]} ${l.year}, $hh:$mm';
}

/// Expandable order card showing its items. Used by users & admins.
class OrderCard extends StatelessWidget {
  final Order order;
  final Widget? trailing;
  final bool showCustomer;

  const OrderCard({
    super.key,
    required this.order,
    this.trailing,
    this.showCustomer = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = orderStatusColor(order.status);
    return HsrPanel(
      borderColor: color.withValues(alpha: 0.35),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          iconColor: AppTheme.gold,
          collapsedIconColor: AppTheme.textMuted,
          title: Row(
            children: [
              Expanded(
                child: Text(
                  order.id,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              StatusBadge(status: order.status),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    showCustomer
                        ? '${order.userName} · ${formatDate(order.createdAt)}'
                        : formatDate(order.createdAt),
                    style: AppTheme.caption,
                  ),
                ),
                Text(
                  formatRupiah(order.total),
                  style: const TextStyle(
                    color: AppTheme.goldLight,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          children: [
            const OrnamentDivider(),
            const SizedBox(height: 10),
            for (final it in order.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: NetImage(
                        url: it.image,
                        type: it.type,
                        width: 40,
                        height: 40,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${it.quantity} × ${it.name}',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    Text(formatRupiah(it.subtotal), style: AppTheme.bodySmall),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text('Tax ${formatRupiah(order.tax)}', style: AppTheme.caption),
                const Spacer(),
                ?trailing,
              ],
            ),
          ],
        ),
      ),
    );
  }
}
