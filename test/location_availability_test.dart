import 'package:compare_grocery/data/services/pincode_service.dart';
import 'package:compare_grocery/domain/location_availability.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('pincode serviceability', () {
    test('metro PIN codes resolve to their city platforms', () {
      expect(cityForPincode('560034'), 'bengaluru');
      // A recognised metro earns a fuller roster than the conservative
      // default we fall back to for areas we have no mapping for.
      expect(
        platformIdsForPincode('560034').length,
        greaterThan(platformIdsForPincode('999999').length),
      );
      expect(cityForPincode('110001'), 'delhi');
      expect(cityForPincode('700001'), 'kolkata');
    });

    test('longest matching prefix wins', () {
      // 1201xx is Ghaziabad even though 12xx also brushes other ranges.
      expect(cityForPincode('120102'), 'noida');
      expect(cityForPincode('121001'), 'faridabad');
    });

    test('unmapped PIN codes fall back to a non-empty default', () {
      expect(platformIdsForPincode('999999'), isNotEmpty);
    });

    test('a recognized PIN code beats the typed location', () {
      final ids = platformIdsServing(pincode: '700001', location: 'Bengaluru');
      expect(ids, platformIdsForPincode('700001'));
    });

    test('an unmapped PIN code defers to the typed location', () {
      final ids = platformIdsServing(pincode: '999999', location: 'Bengaluru');
      expect(ids, platformIdsAvailableFor('Bengaluru'));
    });
  });

  group('pincode validation', () {
    test('accepts a well-formed PIN code', () {
      expect(pincodeError('560034'), isNull);
    });

    test('empty input is not shouted at', () {
      expect(pincodeError(''), isNull);
    });

    test('rejects short, long, non-numeric and leading-zero codes', () {
      expect(pincodeError('5600'), isNotNull);
      expect(pincodeError('5600341'), isNotNull);
      expect(pincodeError('56OO34'), isNotNull);
      expect(pincodeError('060034'), isNotNull);
    });
  });

  test('recognized metros resolve to their configured platforms', () {
    // Bengaluru is our fullest-coverage metro — every simulated store
    // delivers there, so it doubles as a check that none get dropped.
    expect(
      platformIdsAvailableFor('Koramangala, Bengaluru'),
      containsAll([
        'blinkit',
        'zepto',
        'instamart',
        'bigbasket',
        'jiomart',
        'amazonfresh',
        'flipkartminutes',
      ]),
    );
  });

  test('matching is case-insensitive', () {
    expect(platformIdsAvailableFor('MUMBAI'), platformIdsAvailableFor('mumbai'));
  });

  test('unrecognized locations fall back to a non-empty default', () {
    final ids = platformIdsAvailableFor('Some Random Village');
    expect(ids, isNotEmpty);
  });
}
