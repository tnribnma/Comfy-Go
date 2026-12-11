import 'package:flutter/foundation.dart';
import '../data/services/api_client.dart';
import '../data/services/favorite_repository.dart';

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._repository);

  final FavoriteRepository _repository;

  Set<String> _ids = <String>{};
  String? _email;
  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  String? get error => _error;
  String? get userEmail => _email;
  Set<String> get ids => {..._ids};

  bool isFavorite(String destinationId) => _ids.contains(destinationId);

  Future<void> syncUser(String? email) async {
    if (_email == email) return;

    _email = email;
    if (email == null) {
      _ids = <String>{};
      _loading = false;
      _error = null;
      notifyListeners();
      return;
    }

    await refresh();
  }

  Future<void> refresh() async {
    if (_email == null) return;

    _loading = true;
    notifyListeners();
    try {
      _ids = await _repository.load();
      _error = null;
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> toggle(String destinationId) async {
    final wasFavorite = _ids.contains(destinationId);
    final previous = _ids;

    _ids = wasFavorite
        ? ({..._ids}..remove(destinationId))
        : ({..._ids, destinationId});
    notifyListeners();

    try {
      _ids = wasFavorite
          ? await _repository.remove(destinationId)
          : await _repository.add(destinationId);
      _error = null;
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _ids = previous;
      _error = error.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> remove(String destinationId) async {
    final previous = _ids;
    _ids = {..._ids}..remove(destinationId);
    notifyListeners();

    try {
      _ids = await _repository.remove(destinationId);
      _error = null;
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _ids = previous;
      _error = error.message;
      notifyListeners();
      return false;
    }
  }
}
