import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/destination.dart';
import '../../state/destination_provider.dart';
import '../../widgets/destination_card.dart';
import '../../widgets/empty_state.dart';

class DestinationSearchScreen extends StatefulWidget {
  const DestinationSearchScreen({super.key});

  @override
  State<DestinationSearchScreen> createState() =>
      _DestinationSearchScreenState();
}

class _DestinationSearchScreenState extends State<DestinationSearchScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<DestinationProvider>().query,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openDestination(Destination destination) {
    Navigator.of(context).pushNamed(
      AppRoutes.destinationDetails,
      arguments: DestinationDetailsArgs(destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final destinations = context.watch<DestinationProvider>();
    final results = destinations.results;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.page),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: destinations.setQuery,
            style: theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Search destinations',
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 12,
              ),
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _controller.clear();
                        destinations.setQuery('');
                        setState(() {});
                      },
                    ),
            ),
          ),
        ),
      ),
      body: destinations.loading && destinations.all.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : destinations.error != null && destinations.all.isEmpty
          ? EmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Destinations are out of reach',
              message: destinations.error!,
              actionLabel: 'Try again',
              onAction: destinations.retry,
            )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              itemCount: destinations.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = destinations.categories[index];
                final selected = destinations.category == category;
                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) => destinations.setCategory(category),
                  labelStyle: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.lg,
              AppSpacing.page,
              AppSpacing.md,
            ),
            child: Text(
              results.length == 1
                  ? '1 place found'
                  : '${results.length} places found',
              style: theme.textTheme.labelMedium,
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Nothing here yet',
                    message:
                        'No destinations match your search. Try a broader '
                        'keyword or a different category.',
                    actionLabel: 'Reset filters',
                    onAction: () {
                      _controller.clear();
                      destinations.clearSearch();
                      setState(() {});
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      0,
                      AppSpacing.page,
                      AppSpacing.xxl,
                    ),
                    itemCount: results.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) => DestinationTile(
                      destination: results[index],
                      onTap: () => _openDestination(results[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
