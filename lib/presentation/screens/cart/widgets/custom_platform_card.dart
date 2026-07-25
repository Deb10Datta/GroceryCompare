import 'package:flutter/material.dart';

import '../../../../core/utils/safe_launch.dart';
import '../../../../data/models/custom_platform.dart';
import '../../../widgets/floating_tile.dart';
import '../../../widgets/platform_badge.dart';

/// A store the user added by hand, shown under the scored comparison.
///
/// It deliberately carries no total: we hold no price data for it, and a
/// made-up number here would land in the same list as real ones. Instead it
/// says so plainly and hands off to the store itself.
class CustomPlatformCard extends StatelessWidget {
  const CustomPlatformCard({super.key, required this.platform});

  final CustomPlatform platform;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final asPlatform = platform.asGroceryPlatform;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FloatingTile(
        interactive: false,
        child: Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: theme.colorScheme.outline,
              style: BorderStyle.solid,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    PlatformBadge(platform: asPlatform, size: 32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            platform.name,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Added by you',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'No price data',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  manualCheckMessage,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: () => _open(context, asPlatform.websiteUri),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: Text(
                      platform.websiteUrl.isEmpty
                          ? 'Look up ${platform.name}'
                          : 'Open ${platform.name}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final launched = await safeLaunchUrl(uri);
    if (!launched) {
      messenger.showSnackBar(
        SnackBar(content: Text("Couldn't open ${platform.name}.")),
      );
    }
  }
}
