import 'package:flutter/material.dart';

/// Small pill selector for a product's pack-size variants (e.g. 500 ml / 1
/// l / 2 l), shared between the product grid card and product detail screen
/// so both switch between the same sibling products the same way.
class PackSizePillRow extends StatelessWidget {
  final List<String> units;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const PackSizePillRow({
    super.key,
    required this.units,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < units.length; i++)
          GestureDetector(
            onTap: () => onSelected(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: i == selectedIndex
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                units[i],
                style: theme.textTheme.labelSmall?.copyWith(
                  color: i == selectedIndex
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
