import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/trip.dart';

class TripRepository {
  TripRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyPrefix = 'comfygo.trips.';

  String _keyFor(String email) => '$_keyPrefix${email.trim().toLowerCase()}';

  Future<List<Trip>> load(String email) async {
    final raw = _prefs.getString(_keyFor(email));
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Trip.fromJson)
          .toList();
    } on FormatException {
      return [];
    }
  }

  Future<void> save(String email, List<Trip> trips) async {
    final payload = jsonEncode(trips.map((trip) => trip.toJson()).toList());
    await _prefs.setString(_keyFor(email), payload);
  }
}
