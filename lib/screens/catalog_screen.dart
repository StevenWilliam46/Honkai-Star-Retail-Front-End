import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    final resourceService = context.watch<ResourceService>();
    final cartService = context.read<CartService>();

    List<Resource> filtered = resourceService.resources;
    if (_selectedFilter != null) {
      filtered = filtered.where((r) => r.type == _selectedFilter).toList();
    }

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            pinned: true,
            backgroundColor: AppTheme.cardBg,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Shop Products', style: AppTheme.headingMedium),
            ),
          ),

          // Filter
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(
                      'All',
                      null,
                      resourceService.resources.length,
                    ),
                    ...ResourceType.allTypes.map((type) {
                      final count = resourceService.resources
                          .where((r) => r.type == type)
                          .length;
                      return _buildFilterChip(type, type, count);
                    }),
                  ],
                ),
              ),
            ),
          ),

          // Products Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final resource = filtered[index];
                return _buildProductCard(resource, cartService);
              }, childCount: filtered.length),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String? type, int count) {
    final isSelected = _selectedFilter == type;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilter = type),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            color: isSelected ? null : AppTheme.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : AppTheme.primary.withAlpha((0.3 * 255).round()),
            ),
          ),
          child: Text(
            '$label ($count)',
            style: TextStyle(
              color: isSelected ? Colors.white : AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(Resource resource, CartService cartService) {
    final isOutOfStock = resource.stock <= 0;
    final isLowStock = resource.stock > 0 && resource.stock <= 5;

    return GestureDetector(
      onTap: () {
        _showProductDetails(context, resource, cartService);
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOutOfStock
                ? AppTheme.error.withAlpha((0.3 * 255).round())
                : AppTheme.primary.withAlpha((0.2 * 255).round()),
          ),
          boxShadow: [AppTheme.shadowMd],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with Stock Badge
            Stack(
              children: [
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    image: DecorationImage(
                      image: NetworkImage(resource.image),
                      fit: BoxFit.cover,
                      onError: (exception, stackTrace) {},
                    ),
                    color: AppTheme.background,
                  ),
                  child: isOutOfStock
                      ? Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha((0.6 * 255).round()),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              'OUT OF STOCK',
                              style: TextStyle(
                                color: AppTheme.error,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : null,
                ),
                // Stock Badge
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isOutOfStock
                          ? AppTheme.error
                          : (isLowStock ? Colors.orange : AppTheme.success),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha((0.3 * 255).round()),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Text(
                      isOutOfStock
                          ? 'No Stock'
                          : isLowStock
                              ? 'Only ${resource.stock} left'
                              : '${resource.stock} available',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resource.name,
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
                      resource.type,
                      style: const TextStyle(
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                    const Spacer(),
                    // Price
                    Text(
                      '${(resource.price ~/ 1000)}K',
                      style: const TextStyle(
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Quick Add to Cart Button
            if (!isOutOfStock)
              Padding(
                padding: const EdgeInsets.all(8),
                child: SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      cartService.addToCart(resource, 1);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: AppTheme.success,
                              ),
                              const SizedBox(width: 12),
                              Text('${resource.name} added to cart'),
                            ],
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_shopping_cart, size: 16),
                    label: const Text('Add'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.all(8),
                child: Container(
                  width: double.infinity,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.error.withAlpha((0.2 * 255).round()),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'Out of Stock',
                      style: TextStyle(
                        color: AppTheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showProductDetails(
    BuildContext context,
    Resource resource,
    CartService cartService,
  ) {
    final quantityCtrl = TextEditingController(text: '1');
    String? quantityError;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image
              Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: NetworkImage(resource.image),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Info
              Text(resource.name, style: AppTheme.headingSmall),
              const SizedBox(height: 8),
              Text(
                resource.type,
                style: const TextStyle(
                  color: AppTheme.accent,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              Text(resource.description, style: AppTheme.bodyMedium),
              const SizedBox(height: 16),

              // Price and Stock - ENHANCED
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Price', style: AppTheme.bodySmall),
                      Text(
                        '${(resource.price ~/ 1000)}K',
                        style: const TextStyle(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Stock Available', style: AppTheme.bodySmall),
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: resource.stock > 0
                              ? AppTheme.success.withAlpha((0.2 * 255).round())
                              : AppTheme.error.withAlpha((0.2 * 255).round()),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          resource.stock > 0
                              ? '${resource.stock} units'
                              : 'Out of Stock',
                          style: TextStyle(
                            color: resource.stock > 0
                                ? AppTheme.success
                                : AppTheme.error,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quantity Input
              Text('Quantity', style: AppTheme.bodyMedium),
              const SizedBox(height: 8),
              TextField(
                controller: quantityCtrl,
                keyboardType: TextInputType.number,
                enabled: resource.stock > 0,
                onChanged: (value) {
                  setState(() {
                    if (value.isEmpty) {
                      quantityError = 'Quantity is required';
                    } else {
                      final qty = int.tryParse(value);
                      if (qty == null) {
                        quantityError = 'Must be a valid number';
                      } else if (qty < 1) {
                        quantityError = 'Quantity must be at least 1';
                      } else if (qty > resource.stock) {
                        quantityError = 'Not enough stock';
                      } else {
                        quantityError = null;
                      }
                    }
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Enter quantity',
                  prefixIcon: const Icon(Icons.shopping_bag_outlined),
                  errorText: quantityError,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: AppTheme.background,
                ),
              ),
              const SizedBox(height: 24),

              // Add to Cart Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: quantityError == null && resource.stock > 0
                        ? AppTheme.primaryGradient
                        : LinearGradient(
                            colors: [
                              AppTheme.primary.withAlpha((0.5 * 255).round()),
                              AppTheme.secondary.withAlpha((0.5 * 255).round()),
                            ],
                          ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: quantityError == null && resource.stock > 0
                        ? () {
                            final qty = int.parse(quantityCtrl.text);
                            cartService.addToCart(resource, qty);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle,
                                      color: AppTheme.success,
                                    ),
                                    const SizedBox(width: 12),
                                    Text('Added $qty to cart'),
                                  ],
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Add to Cart',
                      style: AppTheme.buttonText,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() => quantityCtrl.dispose());
  }

  @override
  void dispose() {
    super.dispose();
  }
}
