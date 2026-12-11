import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../data/models/activity.dart';
import '../../data/models/trip.dart';
import '../../state/trip_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class ActivityFormScreen extends StatefulWidget {
  const ActivityFormScreen({super.key, required this.tripId, this.activity});

  final String tripId;
  final Activity? activity;

  @override
  State<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends State<ActivityFormScreen> {
  static const List<String> _categories = [
    'Sightseeing',
    'Food',
    'Adventure',
    'Culture',
    'Transport',
    'Stay',
    'Shopping',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;

  Trip? _trip;
  late String _category;
  DateTime? _date;
  TimeOfDay? _time;
  String? _dateError;
  bool _saving = false;

  bool get _isEditing => widget.activity != null;

  @override
  void initState() {
    super.initState();
    final activity = widget.activity;
    _trip = context.read<TripProvider>().byId(widget.tripId);

    _titleController = TextEditingController(text: activity?.title ?? '');
    _locationController = TextEditingController(text: activity?.location ?? '');
    _notesController = TextEditingController(text: activity?.notes ?? '');
    _category = activity?.category ?? _categories.first;
    _time = activity?.time;
    _date = activity?.date ?? _defaultDate();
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
    if (today.isAfter(end)) return start;
    return today;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final trip = _trip;
    final now = DateTime.now();
    final first = trip?.startDate ?? DateTime(now.year - 1);
    final last = trip?.endDate ?? DateTime(now.year + 5);

    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? first,
      firstDate: first,
      lastDate: last,
      helpText: 'Which day?',
    );

    if (picked == null || !mounted) return;
    setState(() {
      _date = picked;
      _dateError = null;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
      helpText: 'What time?',
    );
    if (picked == null || !mounted) return;
    setState(() => _time = picked);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    final titleValid = _formKey.currentState?.validate() ?? false;
    setState(() {
      _dateError = Validators.activityDate(_date);
    });

    if (!titleValid || _date == null) return;

    setState(() => _saving = true);
    final provider = context.read<TripProvider>();
    final existing = widget.activity;

    final activity = Activity(
      id: existing?.id ?? 'activity_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      date: _date!,
      category: _category,
      location: _locationController.text.trim(),
      time: _time,
      notes: _notesController.text.trim(),
    );

    final saved = _isEditing
        ? await provider.updateActivity(widget.tripId, activity)
        : await provider.addActivity(widget.tripId, activity);

    if (!mounted) return;
    setState(() => _saving = false);

    if (!saved) {
      showAppSnackBar(
        context,
        provider.error ?? 'Could not save this activity. Please try again.',
        isError: true,
      );
      return;
    }

    showAppSnackBar(
      context,
      _isEditing ? 'Activity updated' : 'Added to your itinerary',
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
    final dayNumber = tripStart != null && _date != null
        ? DateTime(
                _date!.year,
                _date!.month,
                _date!.day,
              ).difference(tripStart).inDays +
              1
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit activity' : 'Add activity'),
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
                  ? 'Plan something worth looking forward to.'
                  : 'For "${trip.title}"'
                        '${dayNumber != null && dayNumber > 0 ? ' · Day $dayNumber' : ''}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: 'Activity',
              controller: _titleController,
              hint: 'Sunrise hike, cooking class, museum visit...',
              prefixIcon: Icons.auto_awesome_outlined,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: Validators.activityTitle,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Category',
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 13.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final category in _categories)
                  ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                    labelStyle: theme.textTheme.labelMedium?.copyWith(
                      color: _category == category
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PickerField(
                        label: 'Day',
                        icon: Icons.calendar_today_rounded,
                        value: _date == null
                            ? 'Pick a day'
                            : Formatters.weekday(_date!),
                        hasValue: _date != null,
                        hasError: _dateError != null,
                        onTap: _pickDate,
                      ),
                      if (_dateError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            _dateError!,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: scheme.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PickerField(
                        label: 'Time',
                        icon: Icons.schedule_rounded,
                        value: _time == null
                            ? 'Anytime'
                            : Formatters.timeOfDay(_time!),
                        hasValue: _time != null,
                        onTap: _pickTime,
                        onClear: _time == null
                            ? null
                            : () => setState(() => _time = null),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Location (optional)',
              controller: _locationController,
              hint: 'Neighbourhood or place name',
              prefixIcon: Icons.place_outlined,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Notes (optional)',
              controller: _notesController,
              hint: 'Booking reference, what to bring, who to meet...',
              maxLines: 4,
              minLines: 3,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.notes,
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
          label: _isEditing ? 'Save activity' : 'Add to itinerary',
          icon: Icons.check_rounded,
          loading: _saving,
          onPressed: _save,
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.icon,
    required this.value,
    required this.onTap,
    this.hasValue = false,
    this.hasError = false,
    this.onClear,
  });

  final String label;
  final IconData icon;
  final String value;
  final VoidCallback onTap;
  final bool hasValue;
  final bool hasError;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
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
            side: BorderSide(
              color: hasError ? scheme.error : scheme.outlineVariant,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 16,
              ),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: scheme.onSurfaceVariant),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: hasValue
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (onClear != null)
                    GestureDetector(
                      onTap: onClear,
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
