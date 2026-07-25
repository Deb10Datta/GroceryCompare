import '../../domain/location_availability.dart';
import '../mock/mock_categories.dart';
import '../mock/mock_coupons.dart';
import '../mock/mock_payment_offers.dart';
import '../mock/mock_platforms.dart';
import '../mock/mock_price_offers.dart';
import '../mock/mock_product_images.dart';
import '../mock/mock_products.dart';
import '../models/coupon.dart';
import '../models/grocery_category.dart';
import '../models/grocery_platform.dart';
import '../models/payment_offer.dart';
import '../models/price_offer.dart';
import '../models/product.dart';
import '../models/product_image_info.dart';

/// Read-only catalog of platforms, products, prices, coupons and payment
/// offers. Backed by static mock data today, but every lookup is behind
/// this repository so a real pricing API could be swapped in later.
///
/// Every list is wrapped unmodifiable so "read-only" is enforced, not just
/// promised — a stray `catalog.platforms.add(...)` throws instead of
/// silently corrupting the catalog for every other screen.
class CatalogRepository {
  CatalogRepository()
    : platforms = List.unmodifiable(mockPlatforms),
      categories = List.unmodifiable(mockCategories),
      products = List.unmodifiable(mockProducts),
      priceOffers = List.unmodifiable(buildMockPriceOffers()),
      coupons = List.unmodifiable(buildMockCoupons()),
      paymentOffers = List.unmodifiable(mockPaymentOffers),
      productImages = Map.unmodifiable(mockProductImages);

  final List<GroceryPlatform> platforms;
  final List<GroceryCategory> categories;
  final List<Product> products;
  final List<PriceOffer> priceOffers;
  final List<Coupon> coupons;
  final List<PaymentOffer> paymentOffers;
  final Map<String, ProductImageInfo> productImages;

  /// A real photo for this product family, if one was confidently sourced —
  /// see tool/refresh_product_images.dart. Absent means fall back to emoji.
  ProductImageInfo? imageInfoFor(String familyId) => productImages[familyId];

  GroceryPlatform platformById(String id) =>
      platforms.firstWhere((p) => p.id == id);

  Product productById(String id) => products.firstWhere((p) => p.id == id);

  /// Null-safe lookup for IDs that may have been persisted (cart/bookmarks)
  /// before a catalog change and no longer exist.
  Product? productByIdOrNull(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  GroceryCategory categoryById(String id) =>
      categories.firstWhere((c) => c.id == id);

  List<Product> productsByCategory(String categoryId) =>
      products.where((p) => p.categoryId == categoryId).toList();

  /// All pack-size variants sharing a family, in catalog order.
  List<Product> productsInFamily(String familyId) =>
      products.where((p) => p.familyId == familyId).toList();

  /// [productsByCategory] grouped by family — one entry per distinct product
  /// a user actually browses, each carrying its pack-size variants.
  List<List<Product>> familiesByCategory(String categoryId) {
    final byFamily = <String, List<Product>>{};
    for (final product in productsByCategory(categoryId)) {
      byFamily.putIfAbsent(product.familyId, () => []).add(product);
    }
    return byFamily.values.toList();
  }

  double priceOf(String productId, String platformId) {
    for (final offer in priceOffers) {
      if (offer.productId == productId && offer.platformId == platformId) {
        return offer.price;
      }
    }
    throw StateError('No price offer for $productId on $platformId');
  }

  Coupon? couponForPlatform(String platformId) {
    for (final coupon in coupons) {
      if (coupon.platformId == platformId) return coupon;
    }
    return null;
  }

  List<PaymentOffer> paymentOffersFor(String platformId) =>
      paymentOffers.where((o) => o.platformId == platformId).toList();

  List<GroceryPlatform> platformsAvailableFor(String location) {
    final ids = platformIdsAvailableFor(location);
    return platforms.where((p) => ids.contains(p.id)).toList();
  }

  /// Serviceability by PIN code first (more precise), falling back to the
  /// free-text location for profiles created before pincodes existed.
  List<GroceryPlatform> platformsServing({
    required String pincode,
    required String location,
  }) {
    final ids = platformIdsServing(pincode: pincode, location: location);
    return platforms.where((p) => ids.contains(p.id)).toList();
  }
}
