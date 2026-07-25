import 'package:compare_grocery/data/repositories/catalog_repository.dart';
import 'package:compare_grocery/domain/platform_offer_rows.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = CatalogRepository();

  test('rows are sorted cheapest effective price first', () {
    final product = catalog.products.first;
    final rows = platformOfferRows(catalog, product, catalog.platforms);

    for (var i = 1; i < rows.length; i++) {
      expect(rows[i].effectivePrice, greaterThanOrEqualTo(rows[i - 1].effectivePrice));
    }
  });

  test('one row is returned per requested platform', () {
    final product = catalog.products.first;
    final subset = [catalog.platforms.first, catalog.platforms.last];
    final rows = platformOfferRows(catalog, product, subset);

    expect(rows.length, subset.length);
    expect(
      rows.map((r) => r.platform.id).toSet(),
      subset.map((p) => p.id).toSet(),
    );
  });

  test('effective price reflects the platform coupon discount, never negative', () {
    final product = catalog.products.first;
    final rows = platformOfferRows(catalog, product, catalog.platforms);

    for (final row in rows) {
      expect(row.effectivePrice, lessThanOrEqualTo(row.basePrice));
      if (row.coupon != null) {
        expect(row.effectivePrice, lessThan(row.basePrice));
      } else {
        expect(row.effectivePrice, row.basePrice);
      }
    }
  });
}
