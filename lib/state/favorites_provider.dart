import 'package:flutter/foundation.dart';
import '../data/services/favorite_repository.dart';

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._repository);

  final FavoriteRepository _repository;

  Set<String> _ids = <String>{};
  String? _email;
  bool _loading = false;

  bool get loading => _loading;
  String? get userEmail => _email;
  Set<String> get ids => {..._ids};

  bool isFavorite(String destinationId) => _ids.contains(destinationId);

  Future<void> syncUser(String? email) async {
    if (_email == email) return;

    _email = email;
    if (email == null) {
      _ids = <String>{};
      _loading = false;
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();
    final loaded = await _repository.load(email);
    if (_email != email) return;
    _ids = loaded;
    _loading = false;
    notifyListeners();
  }

  Future<void> toggle(String destinationId) async {
    if (_ids.contains(destinationId)) {
      _ids = {..._ids}..remove(destinationId);
    } else {
      _ids = {..._ids, destinationId};
    }
    notifyListeners();
    await _persist();
  }

  Future<void> remove(String destinationId) async {
    if (!_ids.contains(destinationId)) return;
    _ids = {..._ids}..remove(destinationId);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final email = _email;
    if (email == null) return;
    await _repository.save(email, _ids);
  }
}
