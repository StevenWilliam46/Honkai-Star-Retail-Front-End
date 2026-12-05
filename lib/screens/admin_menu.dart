import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Admin/admin_Dashboard.dart';
import '../Admin/admin_orders.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'profile_screen.dart';

class AdminMenuScreen extends StatefulWidget {
  const AdminMenuScreen({super.key});

  @override
  State<AdminMenuScreen> createState() => _AdminMenuScreenState();
}

class _AdminMenuScreenState extends State<AdminMenuScreen> {
  int _index = 0;

  static const _pages = [
    AdminDashboardScreen(),
    AdminOrdersScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResourceService>().fetch();
      final orders = context.read<OrderService>();
      orders.fetch();
      orders.fetchStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pending = context.select<OrderService, int>(
      (s) => s.orders.where((o) => o.status == OrderStatus.pending).length,
    );

    return Scaffold(
      extendBody: true,
      body: StarfieldBackground(
        child: IndexedStack(index: _index, children: _pages),
      ),
      bottomNavigationBar: HsrBottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: [
          const HsrNavItem(Icons.warehouse_rounded, 'DEPOT'),
          HsrNavItem(Icons.receipt_long_rounded, 'ORDERS', badge: pending),
          const HsrNavItem(Icons.person_rounded, 'PROFILE'),
        ],
      ),
    );
  }
}
