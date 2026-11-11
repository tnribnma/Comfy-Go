import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteRepository {
  FavoriteRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyPrefix = 'comfygo.favorites.';

  String _keyFor(String email) => '$_keyPrefix${email.trim().toLowerCase()}';

  Future<Set<String>> load(String email) async {
    final raw = _prefs.getString(_keyFor(email));
    if (raw == null || raw.isEmpty) return <String>{};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <String>{};
      return decoded.whereType<String>().toSet();
    } on FormatException {
      return <String>{};
    }
  }

  Future<void> save(String email, Set<String> ids) async {
    await _prefs.setString(_keyFor(email), jsonEncode(ids.toList()));
  }
}
