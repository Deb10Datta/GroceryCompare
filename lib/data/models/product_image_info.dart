/// A real product photo sourced for a product family, hotlinked at runtime
/// rather than bundled — see tool/refresh_product_images.dart for how these
/// get populated and kept fresh.
class ProductImageInfo {
  final String url;
  final String attribution;
  final String sourceUrl;

  const ProductImageInfo({
    required this.url,
    required this.attribution,
    required this.sourceUrl,
  });
}
