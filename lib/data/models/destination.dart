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
    required this.iconName,
    this.latitude = 0,
    this.longitude = 0,
    this.photo = '',
    this.attractions = const [],
    this.restaurants = const [],
    this.accommodations = const [],
    this.transport = const [],
    this.budget = const TravelBudget(),
  });

  final String id;
  final String name;
  final String country;

  /// The administrative division this place belongs to (Dhaka, Chattogram...).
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

  final String iconName;

  final double latitude;
  final double longitude;

  /// Photo asset key; falls back to the destination id when empty.
  final String photo;

  /// Famous places inside or around this destination.
  final List<Attraction> attractions;

  /// Restaurants and the dishes they are known for.
  final List<Restaurant> restaurants;

  /// Places to stay, with indicative nightly prices.
  final List<Accommodation> accommodations;

  /// How to get here and which option suits which traveller.
  final List<TransportOption> transport;

  /// Indicative per-day spending in Bangladeshi taka.
  final TravelBudget budget;

  String get division => region;

  bool get hasCoordinates => latitude != 0 || longitude != 0;

  String get photoKey => photo.isEmpty ? id : photo;

  IconData get icon => DestinationIcons.of(iconName);

  String get location => '$name, $country';

  String get priceLabel => switch (priceLevel) {
    1 => r'$',
    2 => r'$$',
    _ => r'$$$',
  };

  List<Color> get gradient => DestinationPalette.of(gradientIndex);

  factory Destination.fromJson(Map<String, dynamic> json) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) =>
        (json[key] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(parse)
            .toList();

    return Destination(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Destination',
      country: json['country'] as String? ?? '',
      region: json['region'] as String? ?? '',
      category: json['category'] as String? ?? 'City',
      summary: json['summary'] as String? ?? '',
      description: json['description'] as String? ?? '',
      highlights: (json['highlights'] as List? ?? const [])
          .whereType<String>()
          .toList(),
      tags: (json['tags'] as List? ?? const []).whereType<String>().toList(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviews: (json['reviews'] as num?)?.toInt() ?? 0,
      bestSeason: json['bestSeason'] as String? ?? '',
      priceLevel: (json['priceLevel'] as num?)?.toInt() ?? 2,
      gradientIndex: (json['gradientIndex'] as num?)?.toInt() ?? 0,
      iconName: json['icon'] as String? ?? 'place',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      photo: json['photo'] as String? ?? '',
      attractions: list('attractions', Attraction.fromJson),
      restaurants: list('restaurants', Restaurant.fromJson),
      accommodations: list('accommodations', Accommodation.fromJson),
      transport: list('transport', TransportOption.fromJson),
      budget: json['budget'] is Map<String, dynamic>
          ? TravelBudget.fromJson(json['budget'] as Map<String, dynamic>)
          : const TravelBudget(),
    );
  }
}

class Attraction {
  const Attraction({
    required this.name,
    required this.category,
    required this.distanceKm,
    required this.latitude,
    required this.longitude,
    this.summary = '',
  });

  final String name;
  final String category;
  final double distanceKm;
  final double latitude;
  final double longitude;
  final String summary;

  String get distanceLabel =>
      distanceKm < 1 ? 'Nearby' : '${distanceKm.round()} km away';

  IconData get icon {
    switch (category) {
      case 'Beach':
        return Icons.beach_access_outlined;
      case 'Heritage':
        return Icons.temple_buddhist_outlined;
      case 'Hill':
        return Icons.terrain_outlined;
      case 'Lake':
      case 'Waterfall':
        return Icons.water_outlined;
      case 'Wildlife':
        return Icons.forest_outlined;
      case 'Museum':
        return Icons.museum_outlined;
      case 'Market':
        return Icons.storefront_outlined;
      default:
        return Icons.place_outlined;
    }
  }

  factory Attraction.fromJson(Map<String, dynamic> json) {
    return Attraction(
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'Sightseeing',
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      summary: json['summary'] as String? ?? '',
    );
  }
}

class Restaurant {
  const Restaurant({
    required this.name,
    required this.cuisine,
    required this.signatureDish,
    required this.avgCost,
    required this.rating,
    this.summary = '',
  });

  final String name;
  final String cuisine;
  final String signatureDish;

  /// Indicative cost per person in taka.
  final double avgCost;
  final double rating;
  final String summary;

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      name: json['name'] as String? ?? '',
      cuisine: json['cuisine'] as String? ?? 'Bangladeshi',
      signatureDish: json['signatureDish'] as String? ?? '',
      avgCost: (json['avgCost'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      summary: json['summary'] as String? ?? '',
    );
  }
}

class Accommodation {
  const Accommodation({
    required this.name,
    required this.type,
    required this.pricePerNight,
    required this.rating,
    this.summary = '',
  });

  final String name;
  final String type;

  /// Indicative nightly price in taka.
  final double pricePerNight;
  final double rating;
  final String summary;

  factory Accommodation.fromJson(Map<String, dynamic> json) {
    return Accommodation(
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? 'Hotel',
      pricePerNight: (json['pricePerNight'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      summary: json['summary'] as String? ?? '',
    );
  }
}

class TransportOption {
  const TransportOption({
    required this.mode,
    required this.origin,
    required this.durationHours,
    required this.cost,
    required this.bestFor,
    this.note = '',
  });

  final String mode;
  final String origin;
  final double durationHours;

  /// Indicative one-way fare per person in taka.
  final double cost;
  final String bestFor;
  final String note;

  String get durationLabel {
    if (durationHours < 1) return '${(durationHours * 60).round()} min';
    final hours = durationHours == durationHours.roundToDouble()
        ? durationHours.round().toString()
        : durationHours.toStringAsFixed(1);
    return '$hours hr';
  }

  IconData get icon {
    final value = mode.toLowerCase();
    if (value.contains('flight')) return Icons.flight_takeoff_rounded;
    if (value.contains('train')) return Icons.train_rounded;
    if (value.contains('boat') ||
        value.contains('launch') ||
        value.contains('ship')) {
      return Icons.directions_boat_outlined;
    }
    if (value.contains('jeep') || value.contains('car')) {
      return Icons.directions_car_outlined;
    }
    if (value.contains('rickshaw') || value.contains('cng')) {
      return Icons.electric_rickshaw_outlined;
    }
    return Icons.directions_bus_outlined;
  }

  factory TransportOption.fromJson(Map<String, dynamic> json) {
    return TransportOption(
      mode: json['mode'] as String? ?? '',
      origin: json['origin'] as String? ?? '',
      durationHours: (json['durationHours'] as num?)?.toDouble() ?? 0,
      cost: (json['cost'] as num?)?.toDouble() ?? 0,
      bestFor: json['bestFor'] as String? ?? '',
      note: json['note'] as String? ?? '',
    );
  }
}

class TravelBudget {
  const TravelBudget({
    this.transport = 0,
    this.accommodation = 0,
    this.food = 0,
    this.activities = 0,
    this.total = 0,
  });

  final double transport;
  final double accommodation;
  final double food;
  final double activities;

  /// Indicative cost of one day on the ground (one night included).
  final double total;

  /// Estimated cost for a trip of [days] days, paying for [days] - 1 nights.
  double estimateForDays(int days) {
    final nights = days > 1 ? days - 1 : 1;
    return (transport + food + activities) * days + accommodation * nights;
  }

  factory TravelBudget.fromJson(Map<String, dynamic> json) {
    double value(String key) => (json[key] as num?)?.toDouble() ?? 0;
    final total = value('total');
    return TravelBudget(
      transport: value('transport'),
      accommodation: value('accommodation'),
      food: value('food'),
      activities: value('activities'),
      total: total == 0
          ? value('transport') +
                value('accommodation') +
                value('food') +
                value('activities')
          : total,
    );
  }
}

class Review {
  const Review({
    required this.id,
    required this.userName,
    required this.rating,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String userName;
  final int rating;
  final String body;
  final DateTime createdAt;

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String? ?? '',
      userName: json['userName'] as String? ?? 'Traveler',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      body: json['body'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class DestinationIcons {
  DestinationIcons._();

  static const Map<String, IconData> _icons = {
    'beach_access': Icons.beach_access_outlined,
    'temple_buddhist': Icons.temple_buddhist_outlined,
    'sailing': Icons.sailing_outlined,
    'landscape': Icons.landscape_outlined,
    'location_city': Icons.location_city_outlined,
    'mosque': Icons.mosque_outlined,
    'paragliding': Icons.paragliding_outlined,
    'terrain': Icons.terrain_outlined,
    'water': Icons.water_outlined,
    'ramen_dining': Icons.ramen_dining_outlined,
    'forest': Icons.forest_outlined,
    'scuba_diving': Icons.scuba_diving_outlined,
    'museum': Icons.museum_outlined,
    'castle': Icons.castle_outlined,
    'monument': Icons.account_balance_outlined,
    'park': Icons.park_outlined,
  };

  static IconData of(String name) => _icons[name] ?? Icons.place_outlined;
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
