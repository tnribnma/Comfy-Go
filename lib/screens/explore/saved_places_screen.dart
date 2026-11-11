import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/destination.dart';
import '../../state/destination_provider.dart';
import '../../state/favorites_provider.dart';
import '../../widgets/destination_card.dart';
import '../../widgets/empty_state.dart';

class SavedPlacesScreen extends StatelessWidget {
  const SavedPlacesScreen({super.key});

  void _openDestination(BuildContext context, Destination destination) {
    Navigator.of(context).pushNamed(
      AppRoutes.destinationDetails,
      arguments: DestinationDetailsArgs(destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinations = context.watch<DestinationProvider>();
    final favorites = context.watch<FavoritesProvider>();

    final saved = destinations.all
        .where((d) => favorites.isFavorite(d.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved places')),
      body: saved.isEmpty
          ? EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No saved places yet',
              message:
                  'Tap the heart on a destination to keep it here for later.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.lg,
                AppSpacing.page,
                AppSpacing.xxl,
              ),
              itemCount: saved.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final destination = saved[index];
                return DestinationTile(
                  destination: destination,
                  onTap: () => _openDestination(context, destination),
                );
              },
            ),
    );
  }
}
