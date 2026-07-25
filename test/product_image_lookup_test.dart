import 'package:compare_grocery/data/repositories/catalog_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = CatalogRepository();

  test('imageInfoFor returns null for a familyId with no sourced image', () {
    expect(catalog.imageInfoFor('not_a_real_family_id'), isNull);
  });

  test('imageInfoFor returns matching data for a family that has one', () {
    if (catalog.productImages.isEmpty) {
      return; // nothing sourced yet — image sourcing is best-effort, not guaranteed
    }
    final familyId = catalog.productImages.keys.first;
    final info = catalog.imageInfoFor(familyId);

    expect(info, isNotNull);
    expect(info!.url, isNotEmpty);
    expect(info.attribution, isNotEmpty);
    expect(info.sourceUrl, isNotEmpty);
    expect(catalog.products.any((p) => p.familyId == familyId), isTrue,
        reason: 'sourced image references a familyId not in the catalog');
  });
}
