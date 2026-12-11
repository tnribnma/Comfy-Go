import 'package:flutter/material.dart';

class DestinationPhotos {
  DestinationPhotos._();

  static const Map<String, String> _assets = {
    'beach': 'assets/images/destinations/coxs-bazar.jpg',
    'coxs-bazar': 'assets/images/destinations/coxs-bazar.jpg',
    'island': 'assets/images/destinations/saint-martins.jpg',
    'saint-martins': 'assets/images/destinations/saint-martins.jpg',
    'hill': 'assets/images/destinations/bandarban.jpg',
    'bandarban': 'assets/images/destinations/bandarban.jpg',
    'city': 'assets/images/destinations/dhaka-city.jpg',
    'dhaka-city': 'assets/images/destinations/dhaka-city.jpg',
    'heritage': 'assets/images/destinations/heritage.jpg',
    'lake': 'assets/images/destinations/lake.jpg',
    'waterfall': 'assets/images/destinations/waterfall.jpg',
    'tea': 'assets/images/destinations/srimangal.jpg',
    'srimangal': 'assets/images/destinations/srimangal.jpg',
    'sylhet': 'assets/images/destinations/sylhet.jpg',
    'wildlife': 'assets/images/destinations/sundarbans.jpg',
    'sundarbans': 'assets/images/destinations/sundarbans.jpg',
  };

  static const String authHero = 'assets/images/destinations/coxs-bazar.jpg';

  static String? forKey(String key) => _assets[key.trim().toLowerCase()];
}

class DestinationPhoto extends StatelessWidget {
  const DestinationPhoto({
    super.key,
    required this.photo,
    required this.colors,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  /// Asset key such as `heritage`, `coxs-bazar` or a destination id.
  final String photo;

  final List<Color> colors;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final asset = DestinationPhotos.forKey(photo);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: asset == null
          ? const SizedBox.expand()
          : Image.asset(
              asset,
              fit: fit,
              alignment: alignment,
              width: double.infinity,
              height: double.infinity,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, _, _) => const SizedBox.expand(),
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                if (wasSynchronouslyLoaded) return child;
                return AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOut,
                  child: child,
                );
              },
            ),
    );
  }
}
