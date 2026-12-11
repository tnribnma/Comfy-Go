import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/session_actions.dart';
import '../../state/auth_provider.dart';
import '../../state/trip_provider.dart';
import '../../widgets/app_surface.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showHelp(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Help & support'),
        content: const Text(
          'ComfyGo is designed to be simple. Create a trip, add activities to '
          'your itinerary, and everything syncs to your account '
          'automatically.\n\nIf something feels off, check that the ComfyGo '
          'server is reachable, then pull up your trips again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final user = context.watch<AuthProvider>().user;
    final trips = context.watch<TripProvider>();
    final name = user?.name ?? 'Traveler';
    final plannedDays = trips.trips.fold<int>(
      0,
      (sum, trip) => sum + trip.durationDays,
    );

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.lg,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Profile', style: theme.textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: Container(
                width: 88,
                height: 88,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0E7C6B), Color(0xFF46B79E)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.22),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Text(
                  Formatters.initials(name),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              name,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 3),
            Text(
              user?.email ?? '',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            if ((user?.bio ?? '').isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  user!.bio,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            AppSurface(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Row(
                children: [
                  _Stat(value: '${trips.trips.length}', label: 'Trips'),
                  _Divider(),
                  _Stat(value: '${trips.upcoming.length}', label: 'Upcoming'),
                  _Divider(),
                  _Stat(value: '$plannedDays', label: 'Days planned'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton.icon(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.editProfile),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit profile'),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Account', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            AppSurface(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline_rounded),
                    title: const Text('Personal details'),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.editProfile),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.lock_reset_rounded),
                    title: const Text('Change password'),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.changePassword,
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.favorite_border_rounded),
                    title: const Text('Saved places'),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.savedPlaces),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.help_outline_rounded),
                    title: const Text('Help & support'),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                    onTap: () => _showHelp(context),
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(Icons.logout_rounded, color: scheme.error),
                    title: Text(
                      'Sign out',
                      style: TextStyle(color: scheme.error),
                    ),
                    onTap: () => confirmAndSignOut(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              user == null
                  ? ''
                  : 'Travelling with ComfyGo since '
                        '${Formatters.monthYear(user.createdAt)}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(fontSize: 21),
          ),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}
