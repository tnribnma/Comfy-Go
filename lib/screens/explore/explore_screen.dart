import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/destination.dart';
import '../../state/auth_provider.dart';
import '../../state/destination_provider.dart';
import '../../widgets/app_search_field.dart';
import '../../widgets/destination_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key, this.onOpenProfile});

  final VoidCallback? onOpenProfile;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _openDestination(BuildContext context, Destination destination) {
    Navigator.of(context).pushNamed(
      AppRoutes.destinationDetails,
      arguments: DestinationDetailsArgs(destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final user = context.watch<AuthProvider>().user;
    final destinations = context.watch<DestinationProvider>();
    final results = destinations.results;

    if (destinations.loading && destinations.all.isEmpty) {
      return const SafeArea(
        bottom: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (destinations.error != null && destinations.all.isEmpty) {
      return SafeArea(
        bottom: false,
        child: EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Destinations are out of reach',
          message: destinations.error!,
          actionLabel: 'Try again',
          onAction: destinations.retry,
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.lg,
                AppSpacing.page,
                AppSpacing.xl,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_greeting()},',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Formatters.firstName(user?.name ?? 'Traveler'),
                          style: theme.textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: onOpenProfile,
                    child: Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: scheme.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        Formatters.initials(user?.name ?? 'Traveler'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: AppSearchField(
                hint: 'Search a spot, dish or division',
                onTap: () =>
                    Navigator.of(context)
                        .pushNamed(AppRoutes.destinationSearch),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.page,
              ),
              child: Text(
                'Choose a division',
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                itemCount: destinations.divisions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final division = destinations.divisions[index];
                  final selected = destinations.division == division;
                  return ChoiceChip(
                    label: Text(
                      division == 'All' ? 'All Bangladesh' : division,
                    ),
                    selected: selected,
                    onSelected: (_) => destinations.setDivision(division),
                    labelStyle: theme.textTheme.labelMedium?.copyWith(
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                itemCount: destinations.categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = destinations.categories[index];
                  final selected = destinations.category == category;
                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (_) => destinations.setCategory(category),
                    labelStyle: theme.textTheme.labelMedium?.copyWith(
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: destinations.division == 'All'
                  ? 'Popular right now'
                  : 'Famous in ${destinations.division}',
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.page,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 300,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                itemCount: destinations.featured.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.md),
                itemBuilder: (context, index) {
                  final destination = destinations.featured[index];
                  return FeaturedDestinationCard(
                    destination: destination,
                    onTap: () => _openDestination(context, destination),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: destinations.division == 'All'
                  ? 'All places'
                  : 'Places in ${destinations.division} division',
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              actionLabel: destinations.hasFilters ? 'Clear' : 'See all',
              onAction: () {
                if (destinations.hasFilters) {
                  destinations.clearSearch();
                } else {
                  Navigator.of(context).pushNamed(AppRoutes.destinationSearch);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            if (results.isEmpty)
              const EmptyState(
                compact: true,
                icon: Icons.travel_explore_rounded,
                title: 'No places match that yet',
                message:
                    'Try another division, category or search term.',
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                child: Column(
                  children: [
                    for (final destination in results)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: DestinationTile(
                          destination: destination,
                          onTap: () => _openDestination(context, destination),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
