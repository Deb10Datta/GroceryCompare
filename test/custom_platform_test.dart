import 'package:compare_grocery/data/models/custom_platform.dart';
import 'package:compare_grocery/data/repositories/catalog_repository.dart';
import 'package:compare_grocery/domain/cart_comparator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeStoreUrl', () {
    test('adds https:// to a bare host', () {
      expect(normalizeStoreUrl('dmart.in'), 'https://dmart.in');
    });

    test('upgrades a typed http:// to https', () {
      expect(normalizeStoreUrl('http://dmart.in'), 'https://dmart.in');
    });

    test('keeps an https scheme as-is', () {
      expect(normalizeStoreUrl('https://dmart.in/shop'), 'https://dmart.in/shop');
    });

    test('empty stays empty', () {
      expect(normalizeStoreUrl('   '), '');
    });

    test('rejects something without a dotted host', () {
      expect(normalizeStoreUrl('not a url'), '');
    });

    test('rejects a non-http scheme', () {
      expect(normalizeStoreUrl('javascript:alert(1)'), '');
    });
  });

  group('CustomPlatform', () {
    test('ids are prefixed and recognised as custom', () {
      final p = CustomPlatform.create(name: 'DMart Ready');
      expect(isCustomPlatformId(p.id), isTrue);
      expect(isCustomPlatformId('blinkit'), isFalse);
    });

    test('badge label takes two initials from a two-word name', () {
      expect(CustomPlatform.create(name: 'DMart Ready').badgeLabel, 'DR');
    });

    test('badge label takes two letters from a single word', () {
      expect(CustomPlatform.create(name: 'Reliance').badgeLabel, 'RE');
    });

    test('colour is stable for the same name', () {
      final a = CustomPlatform.create(name: 'DMart Ready');
      final b = CustomPlatform.create(name: 'DMart Ready');
      expect(a.color, b.color);
    });

    test('without a website the search link is a name-scoped web search', () {
      final p = CustomPlatform.create(name: 'DMart Ready');
      final uri = p.asGroceryPlatform.searchUri('milk');
      expect(uri.host, 'www.google.com');
      expect(uri.query, contains('DMart'));
      expect(uri.query, contains('milk'));
    });

    test('json round-trips', () {
      final p = CustomPlatform.create(name: 'DMart Ready', websiteUrl: 'dmart.in');
      final restored = CustomPlatform.fromJson(p.toJson());
      expect(restored, p);
    });
  });

  group('CartComparator guard', () {
    test('refuses to rank a hand-added store', () {
      final comparator = CartComparator(CatalogRepository());
      final custom = CustomPlatform.create(name: 'DMart Ready');
      expect(
        () => comparator.compare(
          const {},
          const {},
          platforms: [custom.asGroceryPlatform],
        ),
        throwsAssertionError,
      );
    });

    test('catalog platforms pass the guard', () {
      final catalog = CatalogRepository();
      final totals = CartComparator(catalog)
          .compare(const {}, const {}, platforms: catalog.platforms);
      expect(totals, hasLength(catalog.platforms.length));
    });
  });

  group('CatalogRepository immutability', () {
    test('exposed lists cannot be mutated', () {
      final catalog = CatalogRepository();
      expect(() => catalog.platforms.removeLast(), throwsUnsupportedError);
      expect(() => catalog.products.removeLast(), throwsUnsupportedError);
      expect(() => catalog.priceOffers.removeLast(), throwsUnsupportedError);
    });
  });
}
