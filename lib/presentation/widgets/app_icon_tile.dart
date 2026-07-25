import 'package:flutter/material.dart';

/// A tinted rounded tile showing a real product photo when one was
/// confidently sourced (see tool/refresh_product_images.dart), falling back
/// to a generated icon otherwise — either an emoji (kept per-product, so
/// items stay visually distinguishable) or a Material icon (used for the
/// more generic category-level artwork).
class AppIconTile extends StatelessWidget {
  final String? imageUrl;
  final String? emoji;
  final IconData? icon;
  final Color color;
  final double size;

  const AppIconTile({
    super.key,
    this.imageUrl,
    this.emoji,
    this.icon,
    required this.color,
    this.size = 44,
  }) : assert(emoji != null || icon != null, 'Provide an emoji or an icon');

  @override
  Widget build(BuildContext context) {
    final fallback = emoji != null
        ? Text(emoji!, style: TextStyle(fontSize: size * 0.5))
        : Icon(icon, color: color, size: size * 0.55);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1.2),
      ),
      child: imageUrl == null
          ? fallback
          : Image.network(
              imageUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              // A broken/removed hotlinked URL (or a still-loading frame)
              // should never show a broken-image glyph — the emoji/icon
              // tile beneath is always a good-enough placeholder.
              errorBuilder: (context, error, stackTrace) => fallback,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : fallback,
            ),
    );
  }
}
