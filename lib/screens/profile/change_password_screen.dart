import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/validators.dart';
import '../../state/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_scaffold.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AuthProvider>().clearError();
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.changePassword(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
    );

    if (!mounted) return;

    if (success) {
      showAppSnackBar(context, 'Password updated');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Change password')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.xxl,
          ),
          children: [
            Text(
              'Choose a password you haven\'t used elsewhere.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: 'Current password',
              controller: _currentController,
              hint: 'Your password now',
              prefixIcon: Icons.lock_outline_rounded,
              obscure: true,
              textInputAction: TextInputAction.next,
              validator: (value) => (value == null || value.isEmpty)
                  ? 'Enter your current password'
                  : null,
              onChanged: (_) => auth.clearError(),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'New password',
              controller: _newController,
              hint: 'At least 8 characters',
              prefixIcon: Icons.lock_reset_rounded,
              obscure: true,
              textInputAction: TextInputAction.next,
              validator: Validators.password,
              onChanged: (_) => auth.clearError(),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Confirm new password',
              controller: _confirmController,
              hint: 'Repeat your new password',
              prefixIcon: Icons.verified_user_outlined,
              obscure: true,
              textInputAction: TextInputAction.done,
              validator: (value) => Validators.confirmPassword(
                value,
                _newController.text,
              ),
              onChanged: (_) => auth.clearError(),
              onFieldSubmitted: (_) => _save(),
            ),
            if (auth.error != null) ...[
              const SizedBox(height: AppSpacing.lg),
              InlineErrorBanner(message: auth.error!),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: AppButton(
          label: 'Update password',
          icon: Icons.check_rounded,
          loading: auth.busy,
          onPressed: _save,
        ),
      ),
    );
  }
}
