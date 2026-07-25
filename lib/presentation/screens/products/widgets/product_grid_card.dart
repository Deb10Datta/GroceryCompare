import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency.dart';
import '../../../../data/models/product.dart';
import '../../../../data/repositories/catalog_repository.dart';
import '../../../../domain/platform_offer_rows.dart';
import '../../../helpers/serving_platforms.dart';
import '../../../widgets/app_icon_tile.dart';
import '../../../widgets/floating_tile.dart';
import '../../../widgets/pack_size_pill_row.dart';
import '../../../widgets/platform_badge.dart';

/// BuyHatke-style product card: artwork on top, pack-size pills when the
/// product has more than one size, then every serving platform's price
/// inline (cheapest first, LOWEST badge on top) instead of just one.
/// Height must be bounded by the parent (horizontal row or grid extent).
class ProductGridCard extends StatefulWidget {
  final List<Product> family;

  const ProductGridCard({super.key, required this.family});

  @override
  State<ProductGridCard> createState() => _ProductGridCardState();
}

class _ProductGridCardState extends State<ProductGridCard> {
  static const _maxVisiblePlatforms = 3;

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final selected = widget.family[_selectedIndex];
    final category = catalog.categoryById(selected.categoryId);
    final imageInfo = catalog.imageInfoFor(selected.familyId);
    final theme = Theme.of(context);
    final palette = theme.extension<AppPalette>()!;

    final rows = platformOfferRows(
      catalog,
      selected,
      watchServingPlatforms(context),
    );
    final visibleRows = rows.take(_maxVisiblePlatforms).toList();
    final extraCount = rows.length - visibleRows.length;

    return FloatingTile(
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/product/${selected.id}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: AppIconTile(
                    imageUrl: imageInfo?.url,
                    emoji: selected.emoji,
                    color: category.color,
                    size: 52,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  selected.displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                if (widget.family.length > 1)
                  PackSizePillRow(
                    units: [for (final p in widget.family) p.unit],
                    selectedIndex: _selectedIndex,
                    onSelected: (i) => setState(() => _selectedIndex = i),
                  )
                else
                  Text(
                    selected.unit,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                const Spacer(),
                for (var i = 0; i < visibleRows.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      children: [
                        PlatformBadge(
                          platform: visibleRows[i].platform,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        if (i == 0)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Text(
                              'LOWEST',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: palette.success,
                                fontWeight: FontWeight.w800,
                                fontSize: 9,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        Expanded(
                          child: Text(
                            visibleRows[i].platform.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Text(
                          formatCurrency(visibleRows[i].effectivePrice),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: i == 0 ? palette.success : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (extraCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '+$extraCount more',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
