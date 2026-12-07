import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/services.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'home_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String? _selectedType;
  String _query = '';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<ResourceService>();
    final user = context.select<AuthService, User?>((a) => a.currentUser);
    final all = service.resources;

    var filtered = all;
    if (_selectedType != null) {
      filtered = filtered.where((r) => r.type == _selectedType).toList();
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      filtered = filtered
          .where(
            (r) =>
                r.name.toLowerCase().contains(q) ||
                r.description.toLowerCase().contains(q),
          )
          .toList();
    }

    // Featured: a 5-star item that is still in stock
    final featured = all.where((r) => r.rarity == 5 && r.stock > 0).toList()
      ..sort((a, b) => b.price.compareTo(a.price));

    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1000 ? 4 : (width >= 640 ? 3 : 2);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppTheme.gold,
        backgroundColor: AppTheme.panelHi,
        onRefresh: service.fetch,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(
                child: PageTitle(
                  eyebrow:
                      'Hello, ${user?.name.split(' ').first ?? 'Trailblazer'}',
                  title: 'Supply Shop',
                  trailing: HsrIconButton(
                    icon: Icons.shopping_bag_outlined,
                    tooltip: 'Cart',
                    onTap: () =>
                        HomeScreen.switchTab(context, HomeScreen.cartTab),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v.trim()),
                  cursorColor: AppTheme.gold,
                  decoration: InputDecoration(
                    hintText: 'Search Light Cones, Stellar Jade, Relics...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                ),
              ),
            ),
            if (featured.isNotEmpty && _query.isEmpty && _selectedType == null)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: _FeaturedBanner(
                    resource: featured.first,
                    onTap: () => showProductSheet(context, featured.first),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 64,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                  children: [
                    TypeFilterChip(
                      label: 'All',
                      icon: Icons.apps_rounded,
                      isSelected: _selectedType == null,
                      onTap: () => setState(() => _selectedType = null),
                    ),
                    for (final type in ResourceType.allTypes) ...[
                      const SizedBox(width: 8),
                      TypeFilterChip(
                        label: type,
                        icon: resourceTypeIcon(type),
                        isSelected: _selectedType == type,
                        onTap: () => setState(() => _selectedType = type),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  title: _selectedType ?? 'All Items',
                  subtitle: '${filtered.length} items available',
                ),
              ),
            ),
            if (service.error != null && all.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: NoticeBox(
                      message: service.error!,
                      onRetry: service.fetch,
                    ),
                  ),
                ),
              )
            else if (service.isLoading && all.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filtered.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.travel_explore_rounded,
                  title: 'No items found',
                  message: 'Try another keyword or category.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    childAspectRatio: 0.66,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  delegate: SliverChildBuilderDelegate((context, i) {
                    final r = filtered[i];
                    return ResourceCard(
                      resource: r,
                      onTap: () => showProductSheet(context, r),
                      onAddToCart: () => _quickAdd(context, r),
                    );
                  }, childCount: filtered.length),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _quickAdd(BuildContext context, Resource r) {
    final cart = context.read<CartService>();
    if (cart.quantityOf(r.id) >= r.stock) {
      showHsrSnack(context, 'Not enough stock for ${r.name}.', error: true);
      return;
    }
    cart.addToCart(r, 1);
    showHsrSnack(context, '${r.name} added to cart');
  }
}

// ---------------------------------------------------------------------
//  Featured banner in "Event Warp" style
// ---------------------------------------------------------------------
class _FeaturedBanner extends StatelessWidget {
  final Resource resource;
  final VoidCallback onTap;

  const _FeaturedBanner({required this.resource, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 170,
        decoration: ShapeDecoration(
          shape: AppTheme.chamfer(
            cut: 22,
            side: BorderSide(color: AppTheme.rarity5.withValues(alpha: 0.6)),
          ),
          shadows: [AppTheme.glow(AppTheme.rarity5, alpha: 0.2, blur: 24)],
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: AppTheme.chamfer(cut: 22)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              NetImage(
                url: resource.image,
                type: resource.type,
                glow: AppTheme.rarity5,
                alignment: Alignment.centerRight,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xF2060912),
                      Color(0xB3060912),
                      Color(0x00060912),
                    ],
                    stops: [0, 0.55, 1],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      color: AppTheme.rarity5,
                      child: const Text(
                        'FEATURED',
                        style: TextStyle(
                          color: AppTheme.ink,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: 220,
                      child: Text(
                        resource.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    RarityStars(stars: resource.rarity, size: 14),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          formatRupiah(resource.price),
                          style: const TextStyle(
                            color: AppTheme.goldLight,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text('View details', style: AppTheme.bodySmall),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppTheme.textSecondary,
                          size: 18,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
//  Product details (bottom sheet)
// ---------------------------------------------------------------------
void showProductSheet(BuildContext context, Resource resource) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ProductSheet(resource: resource),
  );
}

class _ProductSheet extends StatefulWidget {
  final Resource resource;

  const _ProductSheet({required this.resource});

  @override
  State<_ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends State<_ProductSheet> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final r = widget.resource;
    final cart = context.watch<CartService>();
    final available = r.stock - cart.quantityOf(r.id);
    final (light, deep) = AppTheme.rarityColors(r.rarity);
    final canAdd = available > 0 && _qty <= available;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      decoration: ShapeDecoration(
        color: AppTheme.panelSolid,
        shape: BeveledRectangleBorder(
          side: BorderSide(color: light.withValues(alpha: 0.5)),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 240,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipPath(
                    clipper: const ShapeBorderClipper(
                      shape: BeveledRectangleBorder(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(24),
                          topRight: Radius.circular(24),
                        ),
                      ),
                    ),
                    child: NetImage(url: r.image, type: r.type, glow: light),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          deep.withValues(alpha: 0.3),
                          AppTheme.panelSolid,
                        ],
                        stops: const [0.35, 0.7, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: HsrIconButton(
                      icon: Icons.close_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                0,
                24,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RarityStars(stars: r.rarity, size: 18),
                  const SizedBox(height: 8),
                  Text(r.name, style: AppTheme.headingMedium),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(resourceTypeIcon(r.type), size: 15, color: light),
                      const SizedBox(width: 6),
                      Text(
                        r.type,
                        style: TextStyle(
                          color: light,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const OrnamentDivider(),
                  const SizedBox(height: 16),
                  Text(r.description, style: AppTheme.bodyMedium),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoTile(
                          label: 'PRICE',
                          value: formatRupiah(r.price),
                          color: AppTheme.goldLight,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoTile(
                          label: 'STOCK',
                          value: r.stock > 0 ? '${r.stock} units' : 'Sold out',
                          color: r.stock > 0
                              ? AppTheme.success
                              : AppTheme.error,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Text('QUANTITY', style: AppTheme.eyebrow),
                      const Spacer(),
                      _Stepper(
                        value: _qty,
                        min: 1,
                        max: available < 1 ? 1 : available,
                        onChanged: (v) => setState(() => _qty = v),
                      ),
                    ],
                  ),
                  if (cart.quantityOf(r.id) > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${cart.quantityOf(r.id)} already in your cart.',
                      style: AppTheme.caption,
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatRupiah(r.price * _qty),
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 200,
                        child: GradientButton(
                          text: available > 0 ? 'ADD TO CART' : 'SOLD OUT',
                          icon: Icons.add_shopping_cart_rounded,
                          onPressed: canAdd
                              ? () {
                                  cart.addToCart(r, _qty);
                                  Navigator.pop(context);
                                  showHsrSnack(
                                    context,
                                    '$_qty × ${r.name} added to cart',
                                  );
                                }
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InfoTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return HsrPanel(
      cut: 8,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTheme.caption.copyWith(letterSpacing: 2)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Quantity stepper  [ - ]  n  [ + ]
class QuantityStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const QuantityStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, bool enabled, int next) => InkWell(
      customBorder: const CircleBorder(),
      onTap: enabled ? () => onChanged(next) : null,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: enabled ? AppTheme.gold : AppTheme.lineSoft,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? AppTheme.goldLight : AppTheme.textMuted,
        ),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        btn(Icons.remove_rounded, value > min, value - 1),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        btn(Icons.add_rounded, value < max, value + 1),
      ],
    );
  }
}

typedef _Stepper = QuantityStepper;
