import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/services.dart';
import '../widgets/widgets.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'profile_screen.dart';
import 'purchase_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  /// Switch tabs from a child page, e.g. the "Go to Shop" button in an empty cart.
  static void switchTab(BuildContext context, int index) {
    context.findAncestorStateOfType<_HomeScreenState>()?._go(index);
  }

  static const int shopTab = 0;
  static const int cartTab = 1;
  static const int ordersTab = 2;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _pages = [
    CatalogScreen(),
    CartScreen(),
    PurchaseScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResourceService>().fetch();
      context.read<OrderService>().fetch();
    });
  }

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final cartCount = context.select<CartService, int>((c) => c.itemCount);

    return Scaffold(
      extendBody: true,
      body: StarfieldBackground(
        child: IndexedStack(index: _index, children: _pages),
      ),
      bottomNavigationBar: HsrBottomNav(
        currentIndex: _index,
        onTap: _go,
        items: [
          const HsrNavItem(Icons.storefront_rounded, 'SHOP'),
          HsrNavItem(Icons.shopping_bag_rounded, 'CART', badge: cartCount),
          const HsrNavItem(Icons.receipt_long_rounded, 'ORDERS'),
          const HsrNavItem(Icons.person_rounded, 'PROFILE'),
        ],
      ),
    );
  }
}
