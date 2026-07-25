import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../blocs/cart_bloc.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../../domain/platform_offer_rows.dart';
import '../../helpers/serving_platforms.dart';
import '../../widgets/app_icon_tile.dart';
import '../../widgets/pack_size_pill_row.dart';
import '../../widgets/quirky_back_button.dart';
import 'widgets/platform_price_row.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final product = catalog.productById(widget.productId);

    // Compare prices only across the stores delivering to the user.
    final servingPlatforms = watchServingPlatforms(context);
    final hiddenCount = catalog.platforms.length - servingPlatforms.length;
    final rows = platformOfferRows(catalog, product, servingPlatforms);

    final category = catalog.categoryById(product.categoryId);
    final siblings = catalog.productsInFamily(product.familyId);
    final imageInfo = catalog.imageInfoFor(product.familyId);

    return Scaffold(
      appBar: AppBar(title: Text(product.displayName)),
      floatingActionButton: QuirkyBackButton(
        onPressed: () => Navigator.of(context).pop(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              AppIconTile(
                imageUrl: imageInfo?.url,
                emoji: product.emoji,
                color: category.color,
                size: 56,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.displayName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      product.brand.isEmpty
                          ? product.unit
                          : '${product.unit} · by ${product.brand}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (siblings.length > 1) ...[
            const SizedBox(height: 12),
            PackSizePillRow(
              units: [for (final s in siblings) s.unit],
              selectedIndex: siblings.indexOf(product),
              onSelected: (i) => context.replace('/product/${siblings[i].id}'),
            ),
          ],
          if (imageInfo != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Photo: ${imageInfo.attribution}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Compare across platforms',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (hiddenCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '$hiddenCount store${hiddenCount == 1 ? '' : 's'} not shown — '
                'no delivery to your area yet.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 8),
          for (var i = 0; i < rows.length; i++)
            PlatformPriceRow(
              product: product,
              platform: rows[i].platform,
              basePrice: rows[i].basePrice,
              effectivePrice: rows[i].effectivePrice,
              coupon: rows[i].coupon,
              isBest: i == 0,
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('Quantity', style: Theme.of(context).textTheme.titleSmall),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                tooltip: 'Decrease quantity',
                onPressed: _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
              ),
              Text(
                '$_quantity',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                tooltip: 'Increase quantity',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => setState(() => _quantity++),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () {
              context.read<CartBloc>().add(
                CartItemAdded(product.id, quantity: _quantity),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Added $_quantity × ${product.displayName} to cart 🛒',
                  ),
                ),
              );
              setState(() => _quantity = 1);
            },
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Add to cart'),
          ),
        ],
      ),
    );
  }
}
