import '../models/price_offer.dart';
import 'mock_platforms.dart';
import 'mock_products.dart';

// Deterministic per-platform pricing variance so each platform looks
// realistically cheaper/pricier without ever using randomness (keeps
// bookmarked offers stable across app restarts). Indexed by the platform's
// position in mockPlatforms, so this must stay the same length as that list
// — the assert below is what tells you so, instead of a RangeError buried
// in app startup.
const List<double> _platformMultipliers = [
  1.00, // blinkit
  0.94, // zepto
  1.06, // instamart
  0.90, // bigbasket
  1.03, // jiomart
  0.97, // amazonfresh
  1.01, // flipkartminutes
];

List<PriceOffer> buildMockPriceOffers() {
  assert(
    _platformMultipliers.length == mockPlatforms.length,
    'Every platform needs a price multiplier — mockPlatforms has '
    '${mockPlatforms.length}, _platformMultipliers has '
    '${_platformMultipliers.length}. Add one per new platform.',
  );
  final offers = <PriceOffer>[];
  for (var pi = 0; pi < mockProducts.length; pi++) {
    final product = mockProducts[pi];
    for (var ti = 0; ti < mockPlatforms.length; ti++) {
      final platform = mockPlatforms[ti];
      final wobble = ((pi + ti * 3) % 5 - 2) * 0.015;
      final multiplier = _platformMultipliers[ti] + wobble;
      final price = (product.basePrice * multiplier).roundToDouble();
      offers.add(
        PriceOffer(
          productId: product.id,
          platformId: platform.id,
          price: price,
        ),
      );
    }
  }
  return offers;
}
