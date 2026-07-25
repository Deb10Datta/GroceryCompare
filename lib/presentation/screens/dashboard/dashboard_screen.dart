import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../blocs/profile_bloc.dart';
import '../../../blocs/savings_bloc.dart';
import '../../../blocs/theme_mode_cubit.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency.dart';
import '../../../data/models/savings_record.dart';
import '../../widgets/floating_tile.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/theme_wave_toggle.dart';
import 'widgets/savings_master_badge.dart';
import 'widgets/savings_roadmap.dart';
import 'widgets/serviceability_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileBloc>().state;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Savings Story'),
        actions: [
          BlocBuilder<ThemeModeCubit, ThemeMode>(
            builder: (context, mode) {
              // While the stored preference is still `system`, mirror the
              // seascape against whatever brightness the OS is handing us, so
              // the first tap always flips away from the current look.
              final isDark = switch (mode) {
                ThemeMode.dark => true,
                ThemeMode.light => false,
                ThemeMode.system =>
                  MediaQuery.platformBrightnessOf(context) == Brightness.dark,
              };
              return ThemeWaveToggle(
                isDark: isDark,
                onToggle: (value) =>
                    context.read<ThemeModeCubit>().setDark(value),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<SavingsBloc, List<SavingsRecord>>(
        builder: (context, records) {
          final total = records.fold(0.0, (sum, r) => sum + r.amountSaved);
          final active = records
              .where((r) => r.status == OrderStatus.placed)
              .toList();
          final completed = records
              .where((r) => r.status == OrderStatus.delivered)
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FloatingTile(
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  margin: EdgeInsets.zero,
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: ListTile(
                    onTap: () => context.go('/home/products'),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Icon(
                      Icons.shopping_bag_outlined,
                      size: 32,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(
                      'Start shopping',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: const Text(
                      'Browse the catalog and hunt down the best deals',
                    ),
                    trailing: const Icon(Icons.arrow_forward_rounded),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Rectangular account card: everything from onboarding,
              // editable on its own page.
              FloatingTile(
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    onTap: () => context.push('/account'),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: ProfileAvatar(
                      imageBase64: profile.avatarImageBase64,
                      emoji: profile.avatarEmoji,
                      size: 46,
                    ),
                    title: Text(
                      profile.name.isEmpty ? 'Your account' : profile.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: const Text('View or edit your details'),
                    trailing: const Icon(Icons.arrow_forward_rounded),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // The one place the app reports store coverage — it also owns
              // the Google handoff and the "add a store by hand" flow.
              const ServiceabilityCard(),
              const SizedBox(height: 24),
              FloatingTile(
                interactive: false,
                child: SavingsMasterBadge(totalSavings: total),
              ),
              const SizedBox(height: 24),
              Text(
                'Savings Roadmap 🗺️',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              SavingsRoadmap(totalSavings: total),
              const SizedBox(height: 24),
              if (active.isNotEmpty) ...[
                Text(
                  'Active orders 🚚',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                ...active.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FloatingTile(
                      child: Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          leading: const Icon(Icons.local_shipping_outlined),
                          title: Text('Order on ${r.platformName}'),
                          subtitle: Text(
                            DateFormat('MMM d, y · h:mm a').format(r.timestamp),
                          ),
                          trailing: OutlinedButton(
                            onPressed: () => context.read<SavingsBloc>().add(
                              OrderMarkedDelivered(r.id),
                            ),
                            child: const Text('Mark delivered'),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              Text(
                'Order history',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (completed.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No delivered orders yet — go save some money! 💸',
                  ),
                )
              else
                ...completed.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FloatingTile(
                      interactive: false,
                      child: Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          leading: const Icon(Icons.receipt_long),
                          title: Text(
                            'Saved ${formatCurrency(r.amountSaved)} on ${r.platformName}',
                          ),
                          subtitle: Text(
                            DateFormat('MMM d, y · h:mm a').format(r.timestamp),
                          ),
                          trailing: Icon(
                            Icons.check_circle,
                            color: Theme.of(context).extension<AppPalette>()!.success,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
