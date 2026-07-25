// Sources (and re-sources, weekly via CI) a real packaging/produce photo per
// product family. Branded goods are matched against Open Food Facts;
// unbranded fresh produce (fresh_vegetables / fresh_fruits) against
// Wikimedia Commons, since OFF is a barcode database and has essentially no
// raw-produce coverage, while Commons is unreliable for branded packaging
// (see the plan this script implements for the live-tested reasoning).
//
// Usage: dart run tool/refresh_product_images.dart
//
// Idempotent and safe to re-run: a family only gets overwritten when a new
// confident match is found; otherwise its previous entry (if any) is kept.

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:compare_grocery/data/mock/mock_product_images.dart';
import 'package:compare_grocery/data/mock/mock_products.dart';
import 'package:compare_grocery/data/models/product.dart';

const _userAgent =
    'CompareGrocery/1.0 (+https://github.com/Deb10Datta/GroceryCompare)';
const _produceCategories = {'fresh_vegetables', 'fresh_fruits'};

Future<void> main() async {
  final client = http.Client();
  try {
    final families = <String, Product>{};
    for (final product in mockProducts) {
      families.putIfAbsent(product.familyId, () => product);
    }

    final result = <String, _SourcedImage>{};
    var newMatches = 0;
    var kept = 0;
    var unmatched = 0;

    for (final entry in families.entries) {
      final familyId = entry.key;
      final product = entry.value;
      final isProduce = _produceCategories.contains(product.categoryId);

      final fresh = isProduce
          ? await _lookupCommons(client, product.name)
          : await _lookupOpenFoodFacts(client, product.brand, product.name);

      if (fresh != null) {
        result[familyId] = fresh;
        newMatches++;
      } else if (mockProductImages.containsKey(familyId)) {
        final existing = mockProductImages[familyId]!;
        result[familyId] = _SourcedImage(
          url: existing.url,
          attribution: existing.attribution,
          sourceUrl: existing.sourceUrl,
        );
        kept++;
      } else {
        unmatched++;
      }
    }

    await _writeOutput(result);
    stdout.writeln(
      'Refreshed product images: $newMatches new/updated, $kept kept from '
      'previous run, $unmatched with no confident match '
      '(${families.length} families total).',
    );
  } finally {
    client.close();
  }
}

class _SourcedImage {
  final String url;
  final String attribution;
  final String sourceUrl;

  const _SourcedImage({
    required this.url,
    required this.attribution,
    required this.sourceUrl,
  });
}

Future<_SourcedImage?> _lookupOpenFoodFacts(
  http.Client client,
  String brand,
  String name,
) async {
  final query = Uri.encodeQueryComponent('$brand $name');
  final uri = Uri.parse(
    'https://search.openfoodfacts.org/search?q=$query&fields=product_name,brands,image_url,code&page_size=5',
  );

  final Map<String, dynamic> body;
  try {
    final response = await client.get(uri, headers: {'User-Agent': _userAgent});
    if (response.statusCode != 200) return null;
    body = jsonDecode(response.body) as Map<String, dynamic>;
  } catch (_) {
    return null;
  }

  final hits = (body['hits'] as List?) ?? const [];
  final brandLower = brand.toLowerCase();
  final nameWords = _significantWords(name);

  for (final hit in hits) {
    final map = hit as Map<String, dynamic>;
    final imageUrl = map['image_url'] as String?;
    if (imageUrl == null || imageUrl.isEmpty) continue;

    final brands = ((map['brands'] as List?) ?? const [])
        .map((b) => b.toString().toLowerCase())
        .toList();
    final brandOk = brands.any(
      (b) => b.contains(brandLower) || brandLower.contains(b),
    );
    if (!brandOk) continue;

    final productName = (map['product_name'] as String? ?? '').toLowerCase();
    final overlap = nameWords.where((w) => productName.contains(w)).length;
    if (nameWords.isNotEmpty && overlap < (nameWords.length / 2).ceil()) {
      continue;
    }

    final code = map['code']?.toString() ?? '';
    return _SourcedImage(
      url: imageUrl,
      attribution: 'Open Food Facts contributors',
      sourceUrl: 'https://world.openfoodfacts.org/product/$code',
    );
  }
  return null;
}

Future<_SourcedImage?> _lookupCommons(http.Client client, String name) async {
  final query = Uri.encodeQueryComponent('$name filetype:bitmap');
  final uri = Uri.parse(
    'https://commons.wikimedia.org/w/api.php?action=query&generator=search&gsrsearch=$query'
    '&gsrnamespace=6&gsrlimit=5&prop=imageinfo&iiprop=url|extmetadata|mime&format=json',
  );

  final Map<String, dynamic> body;
  try {
    final response = await client.get(uri, headers: {'User-Agent': _userAgent});
    if (response.statusCode != 200) return null;
    body = jsonDecode(response.body) as Map<String, dynamic>;
  } catch (_) {
    return null;
  }

  final pages = (body['query']?['pages'] as Map?) ?? const {};
  final nameLower = name.toLowerCase();

  for (final page in pages.values) {
    final map = page as Map<String, dynamic>;
    final title = (map['title'] as String? ?? '');
    if (!title.toLowerCase().contains(nameLower)) continue;

    final infoList = (map['imageinfo'] as List?) ?? const [];
    if (infoList.isEmpty) continue;
    final info = infoList.first as Map<String, dynamic>;

    final mime = info['mime'] as String? ?? '';
    if (!mime.startsWith('image/')) continue;

    final url = info['url'] as String?;
    if (url == null || url.isEmpty) continue;

    final extmetadata = (info['extmetadata'] as Map?) ?? const {};
    final artist = _stripHtml(
      (extmetadata['Artist']?['value'] as String?) ?? 'unknown author',
    );
    final license =
        (extmetadata['LicenseShortName']?['value'] as String?) ?? 'see source';

    return _SourcedImage(
      url: url,
      attribution: '$artist, $license, via Wikimedia Commons',
      sourceUrl:
          (info['descriptionurl'] as String?) ??
          'https://commons.wikimedia.org',
    );
  }
  return null;
}

List<String> _significantWords(String name) {
  const stopWords = {'the', 'a', 'an', 'of', 'and', 'with', 'no', 'not'};
  return name
      .toLowerCase()
      .split(RegExp(r'[^a-z0-9]+'))
      .where((w) => w.length > 2 && !stopWords.contains(w))
      .toList();
}

String _stripHtml(String s) => s.replaceAll(RegExp(r'<[^>]*>'), '').trim();

String _escapeDartString(String s) => s
    .replaceAll('\\', '\\\\')
    .replaceAll("'", "\\'")
    .replaceAll(r'$', r'\$')
    .replaceAll('\n', ' ');

Future<void> _writeOutput(Map<String, _SourcedImage> result) async {
  final sortedKeys = result.keys.toList()..sort();
  final buffer = StringBuffer()
    ..writeln("import '../models/product_image_info.dart';")
    ..writeln()
    ..writeln('// GENERATED FILE — do not hand-edit. Regenerated by')
    ..writeln('// tool/refresh_product_images.dart, run manually and weekly by')
    ..writeln(
      '// .github/workflows/refresh-product-images.yml. Keyed by Product.familyId;',
    )
    ..writeln('// a family absent here simply falls back to its emoji tile.')
    ..writeln('const Map<String, ProductImageInfo> mockProductImages = {');
  for (final key in sortedKeys) {
    final image = result[key]!;
    buffer.writeln(
      "  '${_escapeDartString(key)}': ProductImageInfo("
      "url: '${_escapeDartString(image.url)}', "
      "attribution: '${_escapeDartString(image.attribution)}', "
      "sourceUrl: '${_escapeDartString(image.sourceUrl)}'),",
    );
  }
  buffer.writeln('};');

  final file = File('lib/data/mock/mock_product_images.dart');
  await file.writeAsString(buffer.toString());
}
