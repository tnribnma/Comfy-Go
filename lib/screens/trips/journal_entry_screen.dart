import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../data/models/trip.dart';
import '../../state/trip_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class JournalEntryScreen extends StatefulWidget {
  const JournalEntryScreen({super.key, required this.tripId, this.entry});

  final String tripId;
  final JournalEntry? entry;

  @override
  State<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends State<JournalEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;

  Trip? _trip;
  late DateTime _date;
  bool _saving = false;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    _trip = context.read<TripProvider>().byId(widget.tripId);
    final entry = widget.entry;
    _titleController = TextEditingController(text: entry?.title ?? '');
    _bodyController = TextEditingController(text: entry?.body ?? '');
    _date = entry?.date ?? _defaultDate();
  }

  DateTime _defaultDate() {
    final trip = _trip;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (trip == null) return today;

    final start = DateTime(
      trip.startDate.year,
      trip.startDate.month,
      trip.startDate.day,
    );
    final end = DateTime(
      trip.endDate.year,
      trip.endDate.month,
      trip.endDate.day,
    );

    if (today.isBefore(start)) return start;
    if (today.isAfter(end)) return end;
    return today;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final trip = _trip;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = trip == null
        ? DateTime(now.year - 1)
        : DateTime(
            trip.startDate.year,
            trip.startDate.month,
            trip.startDate.day,
          );
    final tripEnd = trip == null
        ? DateTime(now.year + 1)
        : DateTime(trip.endDate.year, trip.endDate.month, trip.endDate.day);
    final last = tripEnd.isAfter(today) ? tripEnd : today;

    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(last) ? last : _date,
      firstDate: start,
      lastDate: last,
      helpText: 'Which day is this about?',
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    final provider = context.read<TripProvider>();
    final entry = JournalEntry(
      id:
          widget.entry?.id ??
          'journal_${DateTime.now().microsecondsSinceEpoch}',
      date: _date,
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
    );

    final saved = _isEditing
        ? await provider.updateJournalEntry(widget.tripId, entry)
        : await provider.addJournalEntry(widget.tripId, entry);

    if (!mounted) return;
    setState(() => _saving = false);

    if (!saved) {
      showAppSnackBar(
        context,
        provider.error ?? 'Could not save this entry. Please try again.',
        isError: true,
      );
      return;
    }

    showAppSnackBar(
      context,
      _isEditing ? 'Journal entry updated' : 'Added to your travel journal',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final trip = _trip;
    final tripStart = trip == null
        ? null
        : DateTime(
            trip.startDate.year,
            trip.startDate.month,
            trip.startDate.day,
          );
    final dayNumber = tripStart == null
        ? null
        : DateTime(
                _date.year,
                _date.month,
                _date.day,
              ).difference(tripStart).inDays +
              1;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit journal entry' : 'New journal entry'),
      ),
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
              trip == null
                  ? 'Write down what you want to remember.'
                  : 'For "${trip.title}"'
                        '${dayNumber != null && dayNumber > 0 ? ' · Day $dayNumber' : ''}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: 'Title',
              controller: _titleController,
              hint: 'Sunrise over the bay, the wrong train...',
              prefixIcon: Icons.edit_note_rounded,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: Validators.journalTitle,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Day',
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 13.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 7),
            Material(
              color: scheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(color: scheme.outlineVariant),
              ),
              child: InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          Formatters.weekday(_date),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      Icon(
                        Icons.expand_more_rounded,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Entry',
              controller: _bodyController,
              hint: 'What happened, who you met, what you ate, how it felt…',
              maxLines: 10,
              minLines: 6,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.journalBody,
            ),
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
          label: _isEditing ? 'Save entry' : 'Add to journal',
          icon: Icons.check_rounded,
          loading: _saving,
          onPressed: _save,
        ),
      ),
    );
  }
}
