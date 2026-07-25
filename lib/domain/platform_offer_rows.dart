import '../data/models/coupon.dart';
import '../data/models/grocery_platform.dart';
import '../data/models/product.dart';
import '../data/repositories/catalog_repository.dart';

/// One platform's coupon-adjusted price for a single product, as used by
/// both the product-detail comparison list and the product-grid card.
class PlatformOfferRow {
  final GroceryPlatform platform;
  final double basePrice;
  final double effectivePrice;
  final Coupon? coupon;

  const PlatformOfferRow({
    required this.platform,
    required this.basePrice,
    required this.effectivePrice,
    required this.coupon,
  });
}

/// Every platform's price for [product], cheapest-first. Pass [platforms]
/// to consider only the stores serving the user's area.
List<PlatformOfferRow> platformOfferRows(
  CatalogRepository catalog,
  Product product,
  List<GroceryPlatform> platforms,
) {
  final rows = platforms.map((platform) {
    final base = catalog.priceOf(product.id, platform.id);
    final coupon = catalog.couponForPlatform(platform.id);
    final discount = coupon?.previewDiscount(base) ?? 0;
    return PlatformOfferRow(
      platform: platform,
      basePrice: base,
      effectivePrice: base - discount,
      coupon: coupon,
    );
  }).toList();
  rows.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
  return rows;
}
