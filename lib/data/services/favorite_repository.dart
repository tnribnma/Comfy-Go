import 'api_client.dart';

class FavoriteRepository {
  FavoriteRepository(this._api);

  final ApiClient _api;

  Future<Set<String>> load() async {
    final json = await _api.get('/api/favorites');
    return _readIds(json);
  }

  Future<Set<String>> add(String destinationId) async {
    final json = await _api.put('/api/favorites/$destinationId');
    return _readIds(json);
  }

  Future<Set<String>> remove(String destinationId) async {
    final json = await _api.delete('/api/favorites/$destinationId');
    return _readIds(json);
  }

  Set<String> _readIds(dynamic json) {
    if (json is Map<String, dynamic>) {
      final ids = json['destinationIds'];
      if (ids is List) return ids.whereType<String>().toSet();
    }
    return <String>{};
  }
}
