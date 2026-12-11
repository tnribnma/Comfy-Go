import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../data/models/destination.dart';
import '../../data/models/trip.dart';
import '../../state/destination_provider.dart';
import '../../state/trip_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/destination_card.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.trip, this.prefillDestination});

  final Trip? trip;
  final Destination? prefillDestination;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;

  Destination? _destination;
  DateTimeRange? _range;
  String? _destinationError;
  String? _dateError;
  bool _saving = false;

  bool get _isEditing => widget.trip != null;

  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    _titleController = TextEditingController(text: trip?.title ?? '');
    _notesController = TextEditingController(text: trip?.notes ?? '');

    if (trip != null) {
      _destination = context.read<DestinationProvider>().byId(
        trip.destinationId,
      );
      _range = DateTimeRange(start: trip.startDate, end: trip.endDate);
    } else if (widget.prefillDestination != null) {
      _destination = widget.prefillDestination;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDestination() async {
    final destinations = context.read<DestinationProvider>().all;
    final picked = await showModalBottomSheet<Destination>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.88,
        child: _DestinationPickerSheet(destinations: destinations),
      ),
    );

    if (picked == null || !mounted) return;
    setState(() {
      _destination = picked;
      _destinationError = null;
    });
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 6, 12, 31),
      initialDateRange: _range,
      helpText: 'When are you travelling?',
      saveText: 'Save dates',
      builder: (context, child) =>
          Theme(data: Theme.of(context), child: child!),
    );

    if (picked == null || !mounted) return;
    setState(() {
      _range = picked;
      _dateError = null;
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    final titleValid = _formKey.currentState?.validate() ?? false;
    final range = _range;
    final destination = _destination;

    final dateError = Validators.dateRange(range?.start, range?.end);

    setState(() {
      _destinationError = destination == null
          ? 'Choose where you are going'
          : null;
      _dateError = dateError;
    });

    if (!titleValid || destination == null || dateError != null) return;

    setState(() => _saving = true);
    final provider = context.read<TripProvider>();
    final existing = widget.trip;

    final trip = Trip(
      id: existing?.id ?? 'trip_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      destinationId: destination.id,
      destinationName: destination.name,
      destinationCountry: destination.country,
      startDate: range!.start,
      endDate: range.end,
      createdAt: existing?.createdAt ?? DateTime.now(),
      notes: _notesController.text.trim(),
      activities: existing?.activities ?? const [],
      gradientIndex: destination.gradientIndex,
    );

    final saved = _isEditing
        ? await provider.updateTrip(trip)
        : await provider.addTrip(trip);

    if (!mounted) return;
    setState(() => _saving = false);

    if (!saved) {
      showAppSnackBar(
        context,
        provider.error ?? 'Could not save this trip. Please try again.',
        isError: true,
      );
      return;
    }

    showAppSnackBar(
      context,
      _isEditing ? 'Trip updated' : 'Trip created — start adding plans',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit trip' : 'New trip')),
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
              _isEditing
                  ? 'Adjust the details of your trip.'
                  : 'Start with the basics — you can refine everything later.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: 'Trip name',
              controller: _titleController,
              hint: 'e.g. A slow week in Kyoto',
              prefixIcon: Icons.bookmark_border_rounded,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: Validators.tripTitle,
            ),
            const SizedBox(height: AppSpacing.lg),
            _FieldLabel(label: 'Destination'),
            const SizedBox(height: 7),
            _TapField(
              onTap: _pickDestination,
              hasError: _destinationError != null,
              child: _destination == null
                  ? Text(
                      'Choose a destination',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    )
                  : Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _destination!.gradient,
                            ),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            _destination!.icon,
                            size: 17,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            _destination!.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      ],
                    ),
            ),
            _ErrorText(message: _destinationError),
            const SizedBox(height: AppSpacing.lg),
            _FieldLabel(label: 'Travel dates'),
            const SizedBox(height: 7),
            _TapField(
              onTap: _pickDates,
              hasError: _dateError != null,
              prefixIcon: Icons.calendar_today_rounded,
              child: Text(
                _range == null
                    ? 'Select your dates'
                    : Formatters.dateRangeWithYear(_range!.start, _range!.end),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: _range == null
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                ),
              ),
            ),
            _ErrorText(message: _dateError),
            const SizedBox(height: AppSpacing.sm),
            if (_range != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${Formatters.days(_range!.end.difference(_range!.start).inDays + 1)} '
                  'of travel',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Notes (optional)',
              controller: _notesController,
              hint: 'Flight times, who you\'re travelling with, must-dos...',
              maxLines: 4,
              minLines: 3,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.notes,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppSurface(
              color: scheme.primaryContainer.withValues(alpha: 0.45),
              border: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 18,
                    color: scheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Leave a little space in each day. The best moments on '
                      'a trip are usually the unplanned ones.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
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
          label: _isEditing ? 'Save changes' : 'Create trip',
          icon: _isEditing ? Icons.check_rounded : Icons.add_rounded,
          loading: _saving,
          onPressed: _save,
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontSize: 13.5,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(
        message!,
        style: TextStyle(fontSize: 12.5, color: scheme.error),
      ),
    );
  }
}

class _TapField extends StatelessWidget {
  const _TapField({
    required this.child,
    required this.onTap,
    this.hasError = false,
    this.prefixIcon,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool hasError;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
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
            horizontal: AppSpacing.lg,
            vertical: 16,
          ),
          child: Row(
            children: [
              if (prefixIcon != null) ...[
                Icon(prefixIcon, size: 19, color: scheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(child: child),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 22,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DestinationPickerSheet extends StatefulWidget {
  const _DestinationPickerSheet({required this.destinations});

  final List<Destination> destinations;

  @override
  State<_DestinationPickerSheet> createState() =>
      _DestinationPickerSheetState();
}

class _DestinationPickerSheetState extends State<_DestinationPickerSheet> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _query.trim().toLowerCase();
    final results = query.isEmpty
        ? widget.destinations
        : widget.destinations
              .where(
                (d) => '${d.name} ${d.country} ${d.category} ${d.region}'
                    .toLowerCase()
                    .contains(query),
              )
              .toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              0,
              AppSpacing.page,
              AppSpacing.md,
            ),
            child: Text('Where to?', style: theme.textTheme.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: TextField(
              controller: _controller,
              autofocus: false,
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search places',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Text(
                      widget.destinations.isEmpty
                          ? 'Destinations haven\'t loaded yet. Close this '
                                'sheet and try again.'
                          : 'No destinations match "$_query".',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      0,
                      AppSpacing.page,
                      AppSpacing.xl,
                    ),
                    itemCount: results.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) => DestinationTile(
                      destination: results[index],
                      onTap: () => Navigator.of(context).pop(results[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
