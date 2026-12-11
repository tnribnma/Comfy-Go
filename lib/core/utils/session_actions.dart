import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/auth_provider.dart';
import '../routes/app_routes.dart';
import 'feedback.dart';

Future<void> confirmAndSignOut(BuildContext context) async {
  final confirmed = await showConfirmDialog(
    context,
    title: 'Sign out?',
    message:
        'Your trips stay safe on your account. You can sign back in anytime.',
    confirmLabel: 'Sign out',
    destructive: true,
  );

  if (!confirmed || !context.mounted) return;

  await context.read<AuthProvider>().signOut();
  if (!context.mounted) return;

  Navigator.of(context)
      .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
}
