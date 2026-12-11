import 'package:flutter/material.dart';
import '../../core/assets/destination_photos.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import 'package:provider/provider.dart';
import '../../data/models/destination.dart';
import '../../state/favorites_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/destination_map.dart';
import '../../widgets/destination_reviews.dart';
import '../../widgets/section_header.dart';

class DestinationDetailsScreen extends StatelessWidget {
  const DestinationDetailsScreen({super.key, required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final gradient = destination.gradient;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 320,
            backgroundColor: gradient.first,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton(
                tooltip: 'Back',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: 0.22),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(6),
                child: Consumer<FavoritesProvider>(
                  builder: (context, favorites, _) {
                    final isSaved = favorites.isFavorite(destination.id);
                    return IconButton(
                      tooltip: isSaved ? 'Remove from saved' : 'Save place',
                      onPressed: () async {
                        final ok = await favorites.toggle(destination.id);
                        if (!ok && context.mounted) {
                          showAppSnackBar(
                            context,
                            favorites.error ??
                                'Could not update your saved places.',
                            isError: true,
                          );
                        }
                      },
                      icon: Icon(
                        isSaved
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.22),
                        foregroundColor: Colors.white,
                      ),
                    );
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  DestinationPhoto(
                    photo: destination.photoKey,
                    colors: gradient,
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.34),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.64),
                          ],
                          stops: const [0, 0.45, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.page,
                    right: AppSpacing.page,
                    bottom: AppSpacing.xl,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BANGLADESH',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 11,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          destination.name,
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontSize: 34,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${destination.division} Division',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.xl,
              AppSpacing.page,
              AppSpacing.xxxl,
            ),
            sliver: SliverList.list(
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    AppPill(
                      label: destination.category,
                      icon: destination.icon,
                      background: scheme.primaryContainer,
                      foreground: scheme.onPrimaryContainer,
                    ),
                    AppPill(
                      label: '${destination.rating} (${destination.reviews})',
                      icon: Icons.star_rounded,
                    ),
                    AppPill(
                      label: '${destination.priceLabel} · Mid range',
                      icon: Icons.payments_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  destination.summary,
                  style: theme.textTheme.titleMedium?.copyWith(height: 1.5),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  destination.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
                if (destination.transport.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxl),
                  const SectionHeader(title: 'How to get there'),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < destination.transport.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _TransportCard(
                        option: destination.transport[i],
                        recommended: i == 0,
                      ),
                    ),
                ],
                if (destination.hasCoordinates ||
                    destination.attractions.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxl),
                  const SectionHeader(title: 'Famous places nearby'),
                  const SizedBox(height: AppSpacing.md),
                  AppSurface(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: DestinationMap(destination: destination),
                  ),
                ],
                if (destination.restaurants.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxl),
                  const SectionHeader(title: 'What to eat'),
                  const SizedBox(height: AppSpacing.md),
                  for (final place in destination.restaurants)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _RestaurantCard(restaurant: place),
                    ),
                ],
                if (destination.accommodations.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxl),
                  const SectionHeader(title: 'Where to stay'),
                  const SizedBox(height: AppSpacing.md),
                  for (final stay in destination.accommodations)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _StayCard(stay: stay),
                    ),
                ],
                if (destination.budget.total > 0) ...[
                  const SizedBox(height: AppSpacing.xxl),
                  const SectionHeader(title: 'What it costs'),
                  const SizedBox(height: AppSpacing.md),
                  _BudgetCard(budget: destination.budget),
                ],
                const SizedBox(height: AppSpacing.xxl),
                DestinationReviews(destination: destination),
                const SizedBox(height: AppSpacing.xxl),
                const SectionHeader(title: 'Highlights'),
                const SizedBox(height: AppSpacing.md),
                AppSurface(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < destination.highlights.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 15,
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  destination.highlights[i],
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                const SectionHeader(title: 'Good to know'),
                const SizedBox(height: AppSpacing.md),
                AppSurface(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.wb_sunny_outlined,
                        label: 'Best time to visit',
                        value: destination.bestSeason,
                      ),
                      const Divider(),
                      _InfoRow(
                        icon: Icons.travel_explore_rounded,
                        label: 'Division',
                        value: '${destination.division}, Bangladesh',
                      ),
                      const Divider(),
                      _InfoRow(
                        icon: Icons.savings_outlined,
                        label: 'Daily budget',
                        value: switch (destination.priceLevel) {
                          1 => 'Budget friendly',
                          2 => 'Mid range',
                          _ => 'A little splurge',
                        },
                      ),
                      const Divider(),
                      _InfoRow(
                        icon: Icons.interests_outlined,
                        label: 'Perfect for',
                        value: destination.tags.join(' · '),
                        last: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: AppButton(
          label: 'Plan a trip here',
          icon: Icons.add_rounded,
          onPressed: () => Navigator.of(context).pushNamed(
            AppRoutes.tripForm,
            arguments: TripFormArgs(prefillDestination: destination),
          ),
        ),
      ),
    );
  }
}

class _TransportCard extends StatelessWidget {
  const _TransportCard({required this.option, required this.recommended});

  final TransportOption option;
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              option.icon,
              size: 21,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        option.mode,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      Formatters.taka(option.cost),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'From ${option.origin} · ${option.durationLabel}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (recommended)
                      AppPill(
                        label: 'Recommended',
                        icon: Icons.thumb_up_alt_outlined,
                        background: scheme.primaryContainer,
                        foreground: scheme.onPrimaryContainer,
                      ),
                    AppPill(label: 'Best for ${option.bestFor}'),
                  ],
                ),
                if (option.note.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    option.note,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  const _RestaurantCard({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              Icons.restaurant_outlined,
              size: 20,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        restaurant.name,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    const Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: Color(0xFFE0A02C),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      restaurant.rating.toStringAsFixed(1),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${restaurant.cuisine} · ${restaurant.signatureDish}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'About ${Formatters.taka(restaurant.avgCost)} per person',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (restaurant.summary.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    restaurant.summary,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StayCard extends StatelessWidget {
  const _StayCard({required this.stay});

  final Accommodation stay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              Icons.hotel_outlined,
              size: 20,
              color: scheme.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        stay.name,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      '${Formatters.taka(stay.pricePerNight)} / night',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${stay.type} · ${stay.rating.toStringAsFixed(1)} ★',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (stay.summary.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    stay.summary,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.budget});

  final TravelBudget budget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const tripDays = 3;

    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About ${Formatters.taka(budget.total)} per day',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 2),
          Text(
            'Indicative costs for one traveller, based on local prices.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _BudgetRow(
            icon: Icons.directions_bus_outlined,
            label: 'Getting around, per day',
            value: budget.transport,
          ),
          _BudgetRow(
            icon: Icons.hotel_outlined,
            label: 'Stay, per night',
            value: budget.accommodation,
          ),
          _BudgetRow(
            icon: Icons.restaurant_outlined,
            label: 'Food, per day',
            value: budget.food,
          ),
          _BudgetRow(
            icon: Icons.local_activity_outlined,
            label: 'Activities, per day',
            value: budget.activities,
          ),
          const Divider(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$tripDays days / ${tripDays - 1} nights',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Text(
                '≈ ${Formatters.taka(budget.estimateForDays(tripDays))}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            Formatters.taka(value),
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: scheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
