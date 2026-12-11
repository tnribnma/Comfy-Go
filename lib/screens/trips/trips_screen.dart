import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/feedback.dart';
import '../../data/models/trip.dart';
import '../../state/trip_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/trip_card.dart';

enum _TripFilter { upcoming, past }

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  _TripFilter _filter = _TripFilter.upcoming;

  void _openTripForm({Trip? trip}) {
    Navigator.of(context)
        .pushNamed(AppRoutes.tripForm, arguments: TripFormArgs(trip: trip));
  }

  void _openDetails(Trip trip) {
    Navigator.of(context).pushNamed(
      AppRoutes.tripDetails,
      arguments: TripDetailsArgs(tripId: trip.id),
    );
  }

  Future<void> _deleteTrip(Trip trip) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete this trip?',
      message:
          '"${trip.title}" and its itinerary will be removed from your '
          'account. This can\'t be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final provider = context.read<TripProvider>();
    final deleted = await provider.deleteTrip(trip.id);
    if (!mounted) return;
    showAppSnackBar(
      context,
      deleted ? 'Trip deleted' : provider.error ?? 'Could not delete the trip.',
      isError: !deleted,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final trips = context.watch<TripProvider>();
    final visible = _filter == _TripFilter.upcoming
        ? trips.upcoming
        : trips.past;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.lg,
              AppSpacing.page - 8,
              AppSpacing.lg,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My trips', style: theme.textTheme.headlineMedium),
                      const SizedBox(height: 2),
                      Text(
                        trips.isEmpty
                            ? 'Your next adventure starts here'
                            : '${trips.upcoming.length} upcoming · '
                                  '${trips.past.length} completed',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Create a trip',
                  onPressed: () => _openTripForm(),
                  icon: const Icon(Icons.add_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    minimumSize: const Size(46, 46),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Upcoming',
                  count: trips.upcoming.length,
                  selected: _filter == _TripFilter.upcoming,
                  onTap: () => setState(() => _filter = _TripFilter.upcoming),
                ),
                const SizedBox(width: AppSpacing.sm),
                _FilterChip(
                  label: 'Past',
                  count: trips.past.length,
                  selected: _filter == _TripFilter.past,
                  onTap: () => setState(() => _filter = _TripFilter.past),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: trips.loading && trips.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : trips.error != null && trips.isEmpty
                ? SingleChildScrollView(
                    child: EmptyState(
                      icon: Icons.cloud_off_rounded,
                      title: 'Your trips are out of reach',
                      message: trips.error!,
                      actionLabel: 'Try again',
                      onAction: trips.refresh,
                    ),
                  )
                : visible.isEmpty
                ? SingleChildScrollView(
                    child: EmptyState(
                      icon: Icons.luggage_outlined,
                      title: _filter == _TripFilter.upcoming
                          ? 'No trips planned yet'
                          : 'No past trips',
                      message: _filter == _TripFilter.upcoming
                          ? 'Pick a destination you love and start '
                                'building a comfortable itinerary.'
                          : 'Once a trip wraps up, it will live here with '
                                'all your memories.',
                      actionLabel: _filter == _TripFilter.upcoming
                          ? 'Plan a trip'
                          : null,
                      onAction: _filter == _TripFilter.upcoming
                          ? () => _openTripForm()
                          : null,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      0,
                      AppSpacing.page,
                      AppSpacing.xxl,
                    ),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final trip = visible[index];
                      return TripCard(
                        trip: trip,
                        onTap: () => _openDetails(trip),
                        onEdit: () => _openTripForm(trip: trip),
                        onDelete: () => _deleteTrip(trip),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ChoiceChip(
      label: Text('$label · $count'),
      selected: selected,
      onSelected: (_) => onTap(),
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
