import 'package:compare_grocery/data/repositories/catalog_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = CatalogRepository();

  test('every product has a price offer on every platform', () {
    for (final product in catalog.products) {
      for (final platform in catalog.platforms) {
        expect(
          () => catalog.priceOf(product.id, platform.id),
          returnsNormally,
          reason: 'Missing price for ${product.id} on ${platform.id}',
        );
      }
    }
  });

  test('every platform has exactly one coupon', () {
    for (final platform in catalog.platforms) {
      expect(catalog.couponForPlatform(platform.id), isNotNull);
    }
  });

  test('every product belongs to a known category', () {
    final categoryIds = catalog.categories.map((c) => c.id).toSet();
    for (final product in catalog.products) {
      expect(categoryIds.contains(product.categoryId), isTrue,
          reason: '${product.id} has unknown category ${product.categoryId}');
    }
  });

  test('productsInFamily returns every variant sharing a familyId', () {
    final familyId = catalog.products.first.familyId;
    final siblings = catalog.productsInFamily(familyId);

    expect(siblings, isNotEmpty);
    for (final product in siblings) {
      expect(product.familyId, familyId);
    }
    final expectedCount =
        catalog.products.where((p) => p.familyId == familyId).length;
    expect(siblings.length, expectedCount);
  });

  test('familiesByCategory groups every product in the category exactly once', () {
    for (final category in catalog.categories) {
      final families = catalog.familiesByCategory(category.id);
      final flattened = families.expand((f) => f).toList();

      expect(flattened.length, catalog.productsByCategory(category.id).length);
      expect(flattened.toSet().length, flattened.length,
          reason: 'a product appeared in more than one family group');

      for (final family in families) {
        expect(family, isNotEmpty);
        final familyId = family.first.familyId;
        for (final product in family) {
          expect(product.familyId, familyId);
          expect(product.categoryId, category.id);
        }
      }
    }
  });
}
