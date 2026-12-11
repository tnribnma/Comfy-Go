import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/session_actions.dart';
import '../../state/auth_provider.dart';
import '../../state/settings_provider.dart';
import '../../widgets/app_surface.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showInfo(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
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
    final settings = context.watch<SettingsProvider>();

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
            Text('Settings', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 2),
            Text(
              'Make ComfyGo feel like yours.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.xl),
            _SectionLabel(label: 'Appearance'),
            const SizedBox(height: AppSpacing.sm),
            AppSurface(
              padding: EdgeInsets.zero,
              child: SwitchListTile.adaptive(
                secondary: Icon(
                  settings.isDarkMode
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                ),
                title: const Text('Dark mode'),
                subtitle: const Text('Easier on the eyes at night'),
                value: settings.isDarkMode,
                onChanged: settings.setDarkMode,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _SectionLabel(label: 'Notifications'),
            const SizedBox(height: AppSpacing.sm),
            AppSurface(
              padding: EdgeInsets.zero,
              child: SwitchListTile.adaptive(
                secondary: const Icon(Icons.notifications_outlined),
                title: const Text('Trip reminders'),
                subtitle: const Text('Gentle nudges before you travel'),
                value: settings.notificationsEnabled,
                onChanged: settings.setNotifications,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _SectionLabel(label: 'Account'),
            const SizedBox(height: AppSpacing.sm),
            AppSurface(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline_rounded),
                    title: const Text('Edit profile'),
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
                    leading: const Icon(Icons.mail_outline_rounded),
                    title: const Text('Sign-in email'),
                    subtitle: Text(
                      context.watch<AuthProvider>().user?.email ?? '',
                    ),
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
            _SectionLabel(label: 'About'),
            const SizedBox(height: AppSpacing.sm),
            AppSurface(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.explore_outlined),
                    title: const Text('About ComfyGo'),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                    onTap: () => _showInfo(
                      context,
                      title: 'ComfyGo',
                      message:
                          'ComfyGo helps you plan comfortable, unhurried trips. '
                          'Browse destinations, build day-by-day itineraries '
                          'and keep everything in one calm place.\n\n'
                          'Version 1.0.0',
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Privacy'),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                    onTap: () => _showInfo(
                      context,
                      title: 'Privacy',
                      message:
                          'Your account, trips and saved places are stored on '
                          'the ComfyGo server so they follow you to any device '
                          'you sign in from. No analytics are collected.',
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.help_outline_rounded),
                    title: const Text('Help & support'),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                    onTap: () => _showInfo(
                      context,
                      title: 'Help & support',
                      message:
                          'Create a trip from the Trips tab, then add '
                          'activities to build your itinerary. Everything '
                          'syncs automatically.\n\nStill stuck? Sign out and '
                          'back in — your trips stay on your account.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'ComfyGo 1.0.0',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(label, style: Theme.of(context).textTheme.titleLarge);
  }
}
