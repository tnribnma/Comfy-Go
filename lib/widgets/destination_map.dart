import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/theme/app_spacing.dart';
import '../data/models/destination.dart';

/// Interactive map of a destination with its nearby attractions.
///
/// Tapping a marker or a row in the list below the map centres the map on
/// that place and highlights it.
class DestinationMap extends StatefulWidget {
  const DestinationMap({super.key, required this.destination});

  final Destination destination;

  @override
  State<DestinationMap> createState() => _DestinationMapState();
}

class _DestinationMapState extends State<DestinationMap> {
  final MapController _controller = MapController();
  int? _selected;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  LatLng get _center => LatLng(
    widget.destination.latitude,
    widget.destination.longitude,
  );

  void _select(LatLng point, {required int? index}) {
    setState(() => _selected = index);
    _controller.move(point, 12);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final nearby = widget.destination.attractions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: SizedBox(
            height: 260,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _controller,
                  options: MapOptions(
                    initialCenter: _center,
                    initialZoom: 9,
                    minZoom: 3,
                    maxZoom: 17,
                    backgroundColor: scheme.surfaceContainerHigh,
                    onTap: (_, _) => setState(() => _selected = null),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.comfygo',
                      maxNativeZoom: 19,
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _center,
                          width: 52,
                          height: 52,
                          child: _MapPin(
                            icon: Icons.location_on_rounded,
                            color: scheme.primary,
                            foreground: scheme.onPrimary,
                            emphasis: true,
                            tooltip: widget.destination.name,
                            onTap: () => setState(() => _selected = null),
                          ),
                        ),
                        for (var i = 0; i < nearby.length; i++)
                          if (nearby[i].latitude != 0 ||
                              nearby[i].longitude != 0)
                            Marker(
                              point: LatLng(
                                nearby[i].latitude,
                                nearby[i].longitude,
                              ),
                              width: 38,
                              height: 38,
                              child: _MapPin(
                                icon: nearby[i].icon,
                                color: scheme.surface,
                                foreground: scheme.primary,
                                emphasis: _selected == i,
                                tooltip: nearby[i].name,
                                onTap: () => _select(
                                  LatLng(
                                    nearby[i].latitude,
                                    nearby[i].longitude,
                                  ),
                                  index: i,
                                ),
                              ),
                            ),
                      ],
                    ),
                    Positioned(
                      top: AppSpacing.sm,
                      right: AppSpacing.sm,
                      child: Column(
                        children: [
                          _ZoomButton(
                            icon: Icons.add_rounded,
                            tooltip: 'Zoom in',
                            onPressed: () => _controller.move(
                              _controller.camera.center,
                              _controller.camera.zoom + 1,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _ZoomButton(
                            icon: Icons.remove_rounded,
                            tooltip: 'Zoom out',
                            onPressed: () => _controller.move(
                              _controller.camera.center,
                              _controller.camera.zoom - 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.sm,
                      bottom: AppSpacing.xs,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '© OpenStreetMap',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 9,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (nearby.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < nearby.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Material(
                color: _selected == i
                    ? scheme.primaryContainer.withValues(alpha: 0.55)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  onTap: () => _select(
                    LatLng(nearby[i].latitude, nearby[i].longitude),
                    index: i,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Icon(
                            nearby[i].icon,
                            size: 17,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nearby[i].name,
                                style: theme.textTheme.titleSmall,
                              ),
                              if (nearby[i].summary.isNotEmpty)
                                Text(
                                  nearby[i].summary,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              nearby[i].distanceLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              nearby[i].category,
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({
    required this.icon,
    required this.color,
    required this.foreground,
    required this.emphasis,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color foreground;
  final bool emphasis;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: emphasis ? 10 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, size: emphasis ? 22 : 16, color: foreground),
        ),
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 1,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        visualDensity: VisualDensity.compact,
        iconSize: 18,
        icon: Icon(icon, color: scheme.onSurface),
      ),
    );
  }
}

