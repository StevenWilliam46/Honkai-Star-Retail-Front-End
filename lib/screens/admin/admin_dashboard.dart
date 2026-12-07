import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/services.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import 'admin_resource_form.dart';

/// Admin dashboard: shop stats + product management.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _type;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final orders = context.read<OrderService>();
    await Future.wait([
      context.read<ResourceService>().fetch(),
      orders.fetch(),
      orders.fetchStats(),
    ]);
  }

  Future<void> _openForm([Resource? r]) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AdminResourceFormScreen(resource: r)),
    );
    if (mounted) context.read<OrderService>().fetchStats();
  }

  @override
  Widget build(BuildContext context) {
    final resourceService = context.watch<ResourceService>();
    final stats = context.watch<OrderService>().stats;
    final all = resourceService.resources;

    var filtered = all;
    if (_type != null) {
      filtered = filtered.where((r) => r.type == _type).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (r) =>
                r.name.toLowerCase().contains(q) ||
                r.type.toLowerCase().contains(q),
          )
          .toList();
    }

    final lowStock = all.where((r) => r.stock <= 5).length;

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
            PageTitle(
              eyebrow: 'Conductor Panel',
              title: 'Depot',
              trailing: SizedBox(
                width: 130,
                height: 42,
                child: GradientButton(
                  text: 'ADD',
                  height: 42,
                  icon: Icons.add_rounded,
                  style: HsrButtonStyle.gold,
                  onPressed: () => _openForm(),
                ),
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.75,
              children: [
                _StatCard(
                  label: 'Revenue (completed)',
                  value: formatRupiah(stats?.revenue ?? 0),
                  icon: Icons.payments_rounded,
                  color: AppTheme.rarity5,
                ),
                _StatCard(
                  label: 'Total orders',
                  value: '${stats?.totalOrders ?? 0}',
                  sub: '${stats?.pendingOrders ?? 0} pending',
                  icon: Icons.receipt_long_rounded,
                  color: AppTheme.info,
                ),
                _StatCard(
                  label: 'Products',
                  value: '${all.length}',
                  sub: '${all.where((r) => r.stock == 0).length} sold out',
                  icon: Icons.inventory_2_rounded,
                  color: AppTheme.rarity4,
                ),
                _StatCard(
                  label: 'Low stock (â‰¤5)',
                  value: '$lowStock',
                  sub: '${stats?.totalUsers ?? 0} customers',
                  icon: Icons.warning_amber_rounded,
                  color: lowStock > 0 ? AppTheme.warning : AppTheme.success,
                ),
              ],
            ),
            if (stats != null && stats.topProducts.isNotEmpty) ...[
              const SizedBox(height: 24),
              const SectionHeader(title: 'Best Sellers'),
              const SizedBox(height: 12),
              HsrPanel(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    for (final (i, p) in stats.topProducts.indexed)
                      _TopProductBar(
                        rank: i + 1,
                        name: p.name,
                        quantity: p.quantity,
                        maxQuantity: stats.topProducts.first.quantity,
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Product List',
              subtitle: '${filtered.length} of ${all.length} products',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              cursorColor: AppTheme.gold,
              onChanged: (v) => setState(() => _searchQuery = v.trim()),
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search_rounded),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  TypeFilterChip(
                    label: 'All',
                    isSelected: _type == null,
                    onTap: () => setState(() => _type = null),
                  ),
                  for (final t in ResourceType.allTypes) ...[
                    const SizedBox(width: 8),
                    TypeFilterChip(
                      label: t,
                      icon: resourceTypeIcon(t),
                      isSelected: _type == t,
                      onTap: () => setState(() => _type = t),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (resourceService.error != null)
              NoticeBox(
                message: resourceService.error!,
                onRetry: resourceService.fetch,
              )
            else if (resourceService.isLoading && all.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filtered.isEmpty)
              const EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'No products found',
                message: 'Change the keyword or filter.',
              )
            else
              for (final r in filtered) ...[
                _AdminResourceTile(
                  resource: r,
                  onEdit: () => _openForm(r),
                  onDelete: () => _showDeleteDialog(r, resourceService),
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteDialog(Resource r, ResourceService service) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this product?'),
        content: Text(
          '"${r.name}" will be permanently removed from the catalog.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final err = await service.deleteResource(r.id);
    if (!mounted) return;
    showHsrSnack(context, err ?? '${r.name} deleted', error: err != null);
    if (err == null) context.read<OrderService>().fetchStats();
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return HsrPanel(
      cut: 12,
      padding: const EdgeInsets.all(14),
      borderColor: color.withValues(alpha: 0.35),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color.withValues(alpha: 0.14), const Color(0xE6121A2E)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: AppTheme.caption,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (sub != null)
            Text(sub!, style: AppTheme.caption.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _TopProductBar extends StatelessWidget {
  final int rank;
  final String name;
  final int quantity;
  final int maxQuantity;

  const _TopProductBar({
    required this.rank,
    required this.name,
    required this.quantity,
    required this.maxQuantity,
  });

  @override
  Widget build(BuildContext context) {
    final frac = maxQuantity == 0 ? 0.0 : quantity / maxQuantity;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '$rank',
              style: TextStyle(
                color: rank == 1 ? AppTheme.rarity5 : AppTheme.textMuted,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                LayoutBuilder(
                  builder: (_, c) => Container(
                    width: c.maxWidth * frac,
                    height: 4,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('$quantity sold', style: AppTheme.caption),
        ],
      ),
    );
  }
}

class _AdminResourceTile extends StatelessWidget {
  final Resource resource;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AdminResourceTile({
    required this.resource,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final r = resource;
    final light = AppTheme.rarityColors(r.rarity).$1;
    final stockColor = r.stock == 0
        ? AppTheme.error
        : r.stock <= 5
        ? AppTheme.warning
        : AppTheme.success;

    return HsrPanel(
      padding: const EdgeInsets.all(10),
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
                width: 62,
                height: 62,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(resourceTypeIcon(r.type), size: 12, color: light),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        r.type,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: light,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Diamond(size: 5, color: stockColor),
                    const SizedBox(width: 4),
                    Text(
                      'Stock ${r.stock}',
                      style: TextStyle(
                        color: stockColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(r.price),
                  style: const TextStyle(
                    color: AppTheme.goldLight,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_rounded, size: 19),
            color: AppTheme.gold,
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline_rounded, size: 19),
            color: AppTheme.error,
          ),
        ],
      ),
    );
  }
}
