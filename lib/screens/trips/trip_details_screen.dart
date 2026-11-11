import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/activity.dart';
import '../../data/models/destination.dart';
import '../../data/models/trip.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../state/expense_provider.dart';
import '../../state/trip_provider.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';

class TripDetailsScreen extends StatelessWidget {
  const TripDetailsScreen({super.key, required this.tripId});

  final String tripId;

  void _openActivityForm(BuildContext context, {Activity? activity}) {
    Navigator.of(context).pushNamed(
      AppRoutes.activityForm,
      arguments: ActivityFormArgs(tripId: tripId, activity: activity),
    );
  }

  Future<void> _deleteTrip(BuildContext context, Trip trip) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete this trip?',
      message:
          '"${trip.title}" and its itinerary will be removed from this device. '
          'This can\'t be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    await context.read<TripProvider>().deleteTrip(trip.id);
    if (!context.mounted) return;
    showAppSnackBar(context, 'Trip deleted');
    Navigator.of(context).pop();
  }

  Future<void> _deleteActivity(BuildContext context, Activity activity) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Remove this activity?',
      message: '"${activity.title}" will be removed from your itinerary.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    await context.read<TripProvider>().deleteActivity(tripId, activity.id);
    if (!context.mounted) return;
    showAppSnackBar(context, 'Activity removed');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final trip = context.watch<TripProvider>().byId(tripId);
    final expenseProvider = context.watch<ExpenseProvider>();

    if (trip == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.luggage_outlined,
          title: 'This trip is no longer here',
          message:
              'It may have been deleted. Head back to your trips list '
              'to keep planning.',
        ),
      );
    }

    final gradient = DestinationPalette.of(trip.gradientIndex);
    final groups = trip.activitiesByDay.entries.toList();
    final tripExpenses = expenseProvider.forTrip(trip.id);
    final totalSpent = expenseProvider.totalForTrip(trip.id);
    final startDay = DateTime(
      trip.startDate.year,
      trip.startDate.month,
      trip.startDate.day,
    );

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openActivityForm(context),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add activity'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 250,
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
              PopupMenuButton<String>(
                tooltip: 'Trip options',
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.more_horiz_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    Navigator.of(context).pushNamed(
                      AppRoutes.tripForm,
                      arguments: TripFormArgs(trip: trip),
                    );
                  } else if (value == 'delete') {
                    _deleteTrip(context, trip);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Edit trip'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: scheme.error,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Delete trip',
                          style: TextStyle(color: scheme.error),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: gradient,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -20,
                    bottom: 20,
                    child: Icon(
                      Icons.flight_takeoff_rounded,
                      size: 170,
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.2),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.55),
                          ],
                          stops: const [0, 0.4, 1],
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            trip.isOngoing
                                ? 'Happening now'
                                : Formatters.countdown(trip.startDate),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          trip.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontSize: 27,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          trip.destinationLabel,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Formatters.dateRangeWithYear(
                            trip.startDate,
                            trip.endDate,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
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
              120,
            ),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        icon: Icons.schedule_rounded,
                        label: 'Duration',
                        value: Formatters.days(trip.durationDays),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.event_available_outlined,
                        label: 'Planned',
                        value: Formatters.activities(trip.activities.length),
                      ),
                    ),
                  ],
                ),
                if (trip.notes.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  AppSurface(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.sticky_note_2_outlined,
                              size: 17,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Trip notes',
                              style: theme.textTheme.titleSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          trip.notes,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xxl),
                SectionHeader(
                  title: 'Itinerary',
                  actionLabel: 'Add',
                  onAction: () => _openActivityForm(context),
                ),
                const SizedBox(height: AppSpacing.md),
                if (trip.activities.isEmpty)
                  AppSurface(
                    child: EmptyState(
                      compact: true,
                      icon: Icons.map_outlined,
                      title: 'Your days are wide open',
                      message:
                          'Add a few plans — a hike, a museum, a good '
                          'dinner — and we\'ll lay them out by day.',
                      actionLabel: 'Add activity',
                      onAction: () => _openActivityForm(context),
                    ),
                  )
                else
                  for (final entry in groups) ...[
                    Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.md,
                        bottom: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'Day ${entry.key.difference(startDay).inDays + 1}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '· ${Formatters.weekday(entry.key)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    for (final activity in entry.value)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _ActivityTile(
                          activity: activity,
                          onEdit: () =>
                              _openActivityForm(context, activity: activity),
                          onDelete: () => _deleteActivity(context, activity),
                        ),
                      ),
                  ],
                const SizedBox(height: AppSpacing.xxl),
                SectionHeader(
                  title: 'Expenses',
                  actionLabel: 'Add',
                  onAction: () => Navigator.of(context).pushNamed(
                    AppRoutes.expenseForm,
                    arguments: ExpenseFormArgs(tripId: trip.id),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppSurface(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.payments_outlined,
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Total spent',
                            style: theme.textTheme.titleSmall,
                          ),
                          const Spacer(),
                          Text(
                            Formatters.money(totalSpent),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      if (tripExpenses.isEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'No expenses yet. Add your first one to keep a '
                          'budget.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ] else ...[
                        const SizedBox(height: AppSpacing.md),
                        for (final expense in tripExpenses) ...[
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.sm,
                                    ),
                                  ),
                                  child: Icon(
                                    expense.icon,
                                    size: 17,
                                    color: scheme.primary,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        expense.title,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                      Text(
                                        '${expense.category} · '
                                        '${Formatters.shortDate(expense.date)}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  Formatters.money(expense.amount),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'Expense options',
                                  icon: Icon(
                                    Icons.more_vert_rounded,
                                    size: 18,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  position: PopupMenuPosition.under,
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      Navigator.of(context).pushNamed(
                                        AppRoutes.expenseForm,
                                        arguments: ExpenseFormArgs(
                                          tripId: trip.id,
                                          expense: expense,
                                        ),
                                      );
                                    } else if (value == 'delete') {
                                      expenseProvider.deleteExpense(expense.id);
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text(
                                        'Delete',
                                        style: TextStyle(color: scheme.error),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ],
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 19, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelSmall),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.activity,
    required this.onEdit,
    required this.onDelete,
  });

  final Activity activity;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppSurface(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(activity.icon, size: 19, color: scheme.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      activity.timeLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        activity.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(activity.title, style: theme.textTheme.titleSmall),
                if (activity.location.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          activity.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
                if (activity.notes.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    activity.notes,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Activity options',
            icon: Icon(
              Icons.more_vert_rounded,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
            position: PopupMenuPosition.under,
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit activity')),
              PopupMenuItem(
                value: 'delete',
                child: Text('Remove', style: TextStyle(color: scheme.error)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
