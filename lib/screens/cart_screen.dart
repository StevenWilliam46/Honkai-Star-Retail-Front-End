import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isCheckingOut = false;
  final Map<String, TextEditingController> _quantityControllers = {};
  final Map<String, String?> _quantityErrors = {};

  TextEditingController _getQuantityController(CartItem cartItem) {
    final id = cartItem.resource.id;
    final controller = _quantityControllers.putIfAbsent(
      id,
      () => TextEditingController(text: cartItem.quantity.toString()),
    );

    if (controller.text != cartItem.quantity.toString()) {
      controller.text = cartItem.quantity.toString();
    }

    return controller;
  }

  @override
  Widget build(BuildContext context) {
    final cartService = context.watch<CartService>();

    return SafeArea(
      child: cartService.items.isEmpty
          ? _buildEmptyCart()
          : Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Text(
                        'Shopping Cart',
                        style: AppTheme.headingMedium,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${cartService.itemCount} items',
                          style: const TextStyle(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Items List
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: cartService.items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final cartItem = cartService.items[index];
                      return _buildCartItem(cartItem, cartService);
                    },
                  ),
                ),

                // Checkout Section
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    border: Border(
                      top: BorderSide(color: AppTheme.primary.withOpacity(0.3)),
                    ),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal', style: AppTheme.bodyMedium),
                          Text(
                            '${(cartService.total ~/ 1000)}K',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Tax (10%)', style: AppTheme.bodyMedium),
                          Text(
                            '${((cartService.total * 0.1) ~/ 1000)}K',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: Color(0x000ff444), height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '${((cartService.total * 1.1) ~/ 1000)}K',
                            style: const TextStyle(
                              color: AppTheme.accent,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Checkout Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.accent.withOpacity(0.4),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _isCheckingOut
                                ? null
                                : () => _handleCheckout(cartService),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isCheckingOut
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Proceed to Checkout',
                                    style: AppTheme.buttonText,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: AppTheme.accent.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          const Text('Your cart is empty', style: AppTheme.headingSmall),
          const SizedBox(height: 8),
          const Text(
            'Add some products to get started',
            style: AppTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartItem cartItem, CartService cartService) {
    final quantityCtrl = _getQuantityController(cartItem);
    final quantityError = _quantityErrors[cartItem.resource.id];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // Image
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: NetworkImage(cartItem.resource.image),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cartItem.resource.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${(cartItem.resource.price ~/ 1000)}K each',
                  style: const TextStyle(
                    color: AppTheme.accent,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 32,
                        child: TextField(
                          controller: quantityCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            String? error;
                            if (value.isEmpty) {
                              error = 'Required';
                            } else {
                              final qty = int.tryParse(value);
                              if (qty == null) {
                                error = 'Invalid';
                              } else if (qty < 1) {
                                error = 'Min 1';
                              } else if (qty > cartItem.resource.stock) {
                                error = 'Exceeds stock';
                              } else {
                                error = null;
                                if (qty != cartItem.quantity) {
                                  cartService.updateQuantity(
                                    cartItem.resource.id,
                                    qty,
                                  );
                                }
                              }
                            }

                            setState(() {
                              _quantityErrors[cartItem.resource.id] = error;
                            });
                          },
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            filled: true,
                            fillColor: AppTheme.background,
                            errorText: quantityError,
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${(cartItem.subtotal ~/ 1000)}K',
                      style: const TextStyle(
                        color: AppTheme.success,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Delete Button
          IconButton(
            icon: const Icon(Icons.delete_outline),
            color: AppTheme.error,
            onPressed: () => cartService.removeFromCart(cartItem.resource.id),
            iconSize: 20,
          ),
        ],
      ),
    );
  }

  Future<void> _handleCheckout(CartService cartService) async {
    setState(() => _isCheckingOut = true);

    await cartService.checkout();

    setState(() => _isCheckingOut = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: AppTheme.success),
              SizedBox(width: 12),
              Text('Checkout successful!'),
            ],
          ),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
