import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../purchase_screen.dart' show OrderCard;
import '../../services/services.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

/// Admin: monitor all orders and update their status.
class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String? _filter = OrderStatus.pending;
  final Set<String> _busy = {};

  Future<void> _refresh() async {
    final s = context.read<OrderService>();
    await Future.wait([s.fetch(), s.fetchStats()]);
  }

  Future<void> _setStatus(Order o, String status) async {
    if (status == OrderStatus.cancelled) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Cancel this order?'),
          content: Text(
            'Order ${o.id} from ${o.userName} will be cancelled and its stock restored.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('NO'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: AppTheme.error),
              child: const Text('CANCEL ORDER'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }

    setState(() => _busy.add(o.id));
    final service = context.read<OrderService>();
    final err = await service.updateStatus(o.id, status);
    if (!mounted) return;
    setState(() => _busy.remove(o.id));
    service.fetchStats();
    if (status == OrderStatus.cancelled) {
      context.read<ResourceService>().fetch();
    }
    showHsrSnack(
      context,
      err ?? '${o.id} → ${OrderStatus.label(status)}',
      error: err != null,
    );
  }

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
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            const PageTitle(eyebrow: 'Conductor Panel', title: 'Orders'),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final s in const [
                    OrderStatus.pending,
                    OrderStatus.processing,
                    OrderStatus.completed,
                    OrderStatus.cancelled,
                  ]) ...[
                    TypeFilterChip(
                      label: '${OrderStatus.label(s)} (${count(s)})',
                      isSelected: _filter == s,
                      onTap: () => setState(() => _filter = s),
                    ),
                    const SizedBox(width: 8),
                  ],
                  TypeFilterChip(
                    label: 'All (${service.orders.length})',
                    isSelected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (service.error != null)
              NoticeBox(message: service.error!, onRetry: _refresh)
            else if (service.isLoading && service.orders.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (orders.isEmpty)
              const EmptyState(
                icon: Icons.inbox_outlined,
                title: 'No orders',
                message: 'No orders with this status yet.',
              )
            else
              for (final o in orders) ...[
                OrderCard(
                  order: o,
                  showCustomer: true,
                  trailing: _actions(o),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }

  Widget? _actions(Order o) {
    final next = OrderStatus.nextOf(o.status);
    if (next.isEmpty) return null;
    if (_busy.contains(o.id)) {
      return const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final s in next)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: TextButton(
              onPressed: () => _setStatus(o, s),
              style: TextButton.styleFrom(
                foregroundColor: orderStatusColor(s),
                side: BorderSide(
                  color: orderStatusColor(s).withValues(alpha: 0.5),
                ),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                visualDensity: VisualDensity.compact,
              ),
              child: Text(
                s == OrderStatus.cancelled
                    ? 'CANCEL'
                    : s == OrderStatus.processing
                    ? 'PROCESS'
                    : 'COMPLETE',
                style: const TextStyle(fontSize: 11, letterSpacing: 1),
              ),
            ),
          ),
      ],
    );
  }
}
