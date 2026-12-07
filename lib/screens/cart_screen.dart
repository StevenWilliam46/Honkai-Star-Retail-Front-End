import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/services.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'catalog_screen.dart' show QuantityStepper;
import 'home_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isCheckingOut = false;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartService>();
    final resources = context.watch<ResourceService>();

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: PageTitle(
              eyebrow: 'Cart',
              title: 'Train Cargo',
              trailing: cart.items.isEmpty
                  ? null
                  : TextButton.icon(
                      onPressed: () => _confirmClear(cart),
                      icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                      label: const Text('Clear'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.textSecondary,
                      ),
                    ),
            ),
          ),
          Expanded(
            child: cart.items.isEmpty
                ? EmptyState(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Your cart is empty',
                    message: 'Stock up on supplies before your next journey.',
                    action: SizedBox(
                      width: 200,
                      child: GradientButton(
                        text: 'GO TO SHOP',
                        icon: Icons.storefront_rounded,
                        onPressed: () =>
                            HomeScreen.switchTab(context, HomeScreen.shopTab),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final item = cart.items[i];
                      // Use the latest stock from the server when available
                      final latest =
                          resources.getResourceById(item.resource.id) ??
                          item.resource;
                      return _CartTile(
                        item: item,
                        maxQty: latest.stock,
                        onQty: (q) => cart.updateQuantity(item.resource.id, q),
                        onRemove: () => cart.removeFromCart(item.resource.id),
                      );
                    },
                  ),
          ),
          if (cart.items.isNotEmpty) _summary(cart),
        ],
      ),
    );
  }

  Widget _summary(CartService cart) {
    Widget line(String label, String value, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(
            label,
            style: strong
                ? const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  )
                : AppTheme.bodyMedium,
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: strong ? AppTheme.goldLight : AppTheme.textPrimary,
              fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
              fontSize: strong ? 20 : 14,
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      decoration: BoxDecoration(
        color: AppTheme.bgNavy.withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(color: AppTheme.gold.withValues(alpha: 0.3)),
        ),
      ),
      child: Column(
        children: [
          line('Subtotal (${cart.itemCount} items)', formatRupiah(cart.total)),
          line('Tax 10%', formatRupiah(cart.tax)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: OrnamentDivider(),
          ),
          line('TOTAL', formatRupiah(cart.grandTotal), strong: true),
          const SizedBox(height: 14),
          GradientButton(
            text: 'CHECKOUT',
            icon: Icons.rocket_launch_rounded,
            style: HsrButtonStyle.gold,
            isLoading: _isCheckingOut,
            onPressed: () => _checkout(cart),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(CartService cart) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear the cart?'),
        content: const Text('All items in the cart will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('CLEAR'),
          ),
        ],
      ),
    );
    if (ok == true) cart.clearCart();
  }

  Future<void> _checkout(CartService cart) async {
    final resources = context.read<ResourceService>();
    final orders = context.read<OrderService>();

    setState(() => _isCheckingOut = true);
    try {
      final order = await cart.checkout();
      await Future.wait([resources.fetch(), orders.fetch()]);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => _CheckoutSuccessDialog(order: order),
      );
      if (mounted) HomeScreen.switchTab(context, HomeScreen.ordersTab);
    } on ApiException catch (e) {
      // Stock may have changed; refetch the latest data
      resources.fetch();
      if (mounted) showHsrSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _isCheckingOut = false);
    }
  }
}

class _CartTile extends StatelessWidget {
  final CartItem item;
  final int maxQty;
  final ValueChanged<int> onQty;
  final VoidCallback onRemove;

  const _CartTile({
    required this.item,
    required this.maxQty,
    required this.onQty,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final r = item.resource;
    final over = item.quantity > maxQty;
    final light = AppTheme.rarityColors(r.rarity).$1;

    return HsrPanel(
      padding: const EdgeInsets.all(12),
      borderColor: over ? AppTheme.error : AppTheme.cardBorder,
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: light, width: 2)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: NetImage(
                url: r.image,
                type: r.type,
                width: 76,
                height: 76,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RarityStars(stars: r.rarity, size: 11),
                const SizedBox(height: 2),
                Text(
                  r.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatRupiah(r.price)} / item',
                  style: AppTheme.caption,
                ),
                if (over)
                  Text(
                    'Only $maxQty left',
                    style: AppTheme.caption.copyWith(color: AppTheme.error),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    QuantityStepper(
                      value: item.quantity,
                      min: 1,
                      max: maxQty < 1 ? 1 : maxQty,
                      onChanged: onQty,
                    ),
                    const Spacer(),
                    Text(
                      formatRupiah(item.subtotal),
                      style: const TextStyle(
                        color: AppTheme.goldLight,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Remove',
            icon: const Icon(Icons.close_rounded),
            color: AppTheme.textMuted,
            iconSize: 20,
          ),
        ],
      ),
    );
  }
}

class _CheckoutSuccessDialog extends StatelessWidget {
  final Order order;

  const _CheckoutSuccessDialog({required this.order});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.gold),
                boxShadow: [AppTheme.glow(AppTheme.gold, alpha: 0.4)],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppTheme.goldLight,
                size: 36,
              ),
            ),
            const SizedBox(height: 18),
            const Text('ORDER PLACED', style: AppTheme.eyebrow),
            const SizedBox(height: 8),
            Text(order.id, style: AppTheme.headingSmall),
            const SizedBox(height: 12),
            Text(
              '${order.itemCount} item · ${formatRupiah(order.total)}',
              style: AppTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            const Text(
              'Track the order status in the Orders tab.',
              style: AppTheme.caption,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            GradientButton(
              text: 'VIEW ORDERS',
              icon: Icons.receipt_long_rounded,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
