import 'package:flutter/material.dart';

class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.country,
    required this.region,
    required this.category,
    required this.summary,
    required this.description,
    required this.highlights,
    required this.tags,
    required this.rating,
    required this.reviews,
    required this.bestSeason,
    required this.priceLevel,
    required this.gradientIndex,
    required this.icon,
  });

  final String id;
  final String name;
  final String country;

  final String region;

  final String category;
  final String summary;
  final String description;
  final List<String> highlights;
  final List<String> tags;
  final double rating;
  final int reviews;
  final String bestSeason;

  final int priceLevel;
  final int gradientIndex;
  final IconData icon;

  String get location => '$name, $country';

  String get priceLabel => switch (priceLevel) {
    1 => r'$',
    2 => r'$$',
    _ => r'$$$',
  };

  List<Color> get gradient => DestinationPalette.of(gradientIndex);
}

class DestinationPalette {
  DestinationPalette._();

  static const List<List<Color>> _palettes = [
    [Color(0xFF0E7C6B), Color(0xFF4FB9A1)],
    [Color(0xFFE08A5C), Color(0xFFF3B48F)],
    [Color(0xFF3B6EA5), Color(0xFF7FB2D9)],
    [Color(0xFF7A5CA8), Color(0xFFB49BD8)],
    [Color(0xFFB85C5C), Color(0xFFE39A8F)],
    [Color(0xFF2F7D5D), Color(0xFF8BC7A4)],
    [Color(0xFFA8763E), Color(0xFFDDB98B)],
    [Color(0xFF35636B), Color(0xFF87AEB4)],
  ];

  static List<Color> of(int index) => _palettes[index % _palettes.length];
}
