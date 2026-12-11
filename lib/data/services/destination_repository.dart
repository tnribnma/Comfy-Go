import '../models/destination.dart';
import 'api_client.dart';

class DestinationRepository {
  DestinationRepository(this._api);

  final ApiClient _api;

  static const List<String> categories = [
    'All',
    'Beach',
    'Island',
    'Hill',
    'Nature',
    'Wildlife',
    'Heritage',
    'City',
  ];

  /// The eight administrative divisions of Bangladesh, in the usual order.
  static const List<String> divisions = [
    'All',
    'Dhaka',
    'Chattogram',
    'Sylhet',
    'Khulna',
    'Barishal',
    'Rajshahi',
    'Rangpur',
    'Mymensingh',
  ];

  List<Destination> _catalog = const [];

  List<Destination> all() => List.unmodifiable(_catalog);

  Destination? byId(String id) {
    for (final destination in _catalog) {
      if (destination.id == id) return destination;
    }
    return null;
  }

  List<Destination> search({
    String query = '',
    String category = 'All',
    String division = 'All',
  }) {
    final normalized = query.trim().toLowerCase();

    return _catalog.where((destination) {
      final matchesCategory =
          category == 'All' || destination.category == category;
      if (!matchesCategory) return false;

      final matchesDivision =
          division == 'All' || destination.division == division;
      if (!matchesDivision) return false;

      if (normalized.isEmpty) return true;

      final haystack = [
        destination.name,
        destination.country,
        destination.division,
        destination.category,
        destination.summary,
        ...destination.tags,
        ...destination.restaurants.map((place) => place.signatureDish),
      ].join(' ').toLowerCase();

      return haystack.contains(normalized);
    }).toList();
  }

  Future<List<Destination>> load() async {
    final json = await _api.get('/api/destinations');
    if (json is! List) {
      throw ApiException('The destination catalog could not be loaded.');
    }

    _catalog = json
        .whereType<Map<String, dynamic>>()
        .map(Destination.fromJson)
        .where((destination) => destination.id.isNotEmpty)
        .toList();
    return _catalog;
  }
}
