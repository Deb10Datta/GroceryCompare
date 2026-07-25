import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/custom_platforms_cubit.dart';
import '../../../../blocs/profile_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/safe_launch.dart';
import '../../../../data/models/custom_platform.dart';
import '../../../../data/models/grocery_platform.dart';
import '../../../../data/repositories/catalog_repository.dart';
import '../../../widgets/floating_tile.dart';
import '../../../widgets/platform_badge.dart';
import 'add_store_dialog.dart';

/// The single place the app answers "which grocery apps serve me?".
///
/// Replaces the old split between the one-shot store-setup screen and the
/// dashboard's locality chips: everything the user knows about coverage for
/// their PIN code now lives here and re-resolves whenever the PIN changes.
///
/// Coverage comes from the same local resolution the rest of the app prices
/// against (India Post lookup + city mapping in `location_availability.dart`).
/// None of these platforms publish a serviceability API, so rather than
/// guess, the card hands the user off to a real Google search for their PIN
/// and lets them add anything we missed by hand.
class ServiceabilityCard extends StatelessWidget {
  const ServiceabilityCard({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final profile = context.watch<ProfileBloc>().state;
    final custom = context.watch<CustomPlatformsCubit>().state;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final serving = catalog
        .platformsServing(pincode: profile.pincode, location: profile.location)
        .toList();
    final servingIds = serving.map((p) => p.id).toSet();
    final absent =
        catalog.platforms.where((p) => !servingIds.contains(p.id)).toList();

    final where = profile.pincode.isEmpty ? 'your area' : 'PIN ${profile.pincode}';

    return FloatingTile(
      interactive: false,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.storefront_outlined, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Stores serving $where',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              if (profile.location.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(profile.location, style: theme.textTheme.bodySmall),
              ],
              const SizedBox(height: 12),

              if (serving.isEmpty)
                Text(
                  'None of our known stores list delivery here yet.',
                  style: theme.textTheme.bodyMedium,
                )
              else
                ...serving.map((p) => _StoreRow(
                      platform: p,
                      subtitle: 'Delivers here — included in price comparison',
                      trailing: Icon(
                        Icons.check_circle,
                        size: 20,
                        color: theme.extension<AppPalette>()!.success,
                      ),
                    )),

              ...absent.map((p) => _StoreRow(
                    platform: p,
                    muted: true,
                    subtitle: 'Not in your area yet',
                    trailing: Icon(
                      Icons.remove_circle_outline,
                      size: 20,
                      color: scheme.outline,
                    ),
                  )),

              if (custom.isNotEmpty) ...[
                const Divider(height: 24),
                Text(
                  'Added by you',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ...custom.map(
                  (c) => _StoreRow(
                    platform: c.asGroceryPlatform,
                    subtitle: manualCheckMessage,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      tooltip: 'Remove ${c.name}',
                      onPressed: () =>
                          context.read<CustomPlatformsCubit>().remove(c.id),
                    ),
                  ),
                ),
              ],

              const Divider(height: 24),
              Text(
                "We resolve coverage from India Post plus our own city map — "
                "no store publishes a serviceability API, so this is our best "
                "read, not theirs.",
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _searchOnGoogle(context, profile.pincode),
                    icon: const Icon(Icons.travel_explore, size: 18),
                    label: const Text('Verify on Google'),
                  ),
                  FilledButton.icon(
                    onPressed: () => showAddStoreDialog(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add a store'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Opens the user's actual question in a real Google search rather than
  /// scraping results into the app — the same honest-handoff approach the
  /// checkout flow uses. (Google blocks automated result fetching, and it
  /// is unreachable from Flutter web anyway thanks to CORS.)
  Future<void> _searchOnGoogle(BuildContext context, String pincode) async {
    final messenger = ScaffoldMessenger.of(context);
    final query = 'which online grocery app is available in pin code : '
        '${pincode.isEmpty ? '' : pincode}';
    final uri = Uri.https('www.google.com', '/search', {'q': query.trim()});
    final launched = await safeLaunchUrl(uri);
    if (!launched) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't open a browser for the search.")),
      );
    }
  }
}

class _StoreRow extends StatelessWidget {
  const _StoreRow({
    required this.platform,
    required this.subtitle,
    required this.trailing,
    this.muted = false,
  });

  final GroceryPlatform platform;
  final String subtitle;
  final Widget trailing;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Opacity(
      opacity: muted ? 0.55 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            PlatformBadge(platform: platform, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    platform.name,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }
}
