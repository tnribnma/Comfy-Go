import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';

class ExpenseRepository {
  ExpenseRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyPrefix = 'comfygo.expenses.';

  String _keyFor(String email) => '$_keyPrefix${email.trim().toLowerCase()}';

  Future<List<Expense>> load(String email) async {
    final raw = _prefs.getString(_keyFor(email));
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Expense.fromJson)
          .toList();
    } on FormatException {
      return [];
    }
  }

  Future<void> save(String email, List<Expense> expenses) async {
    final payload = jsonEncode(expenses.map((e) => e.toJson()).toList());
    await _prefs.setString(_keyFor(email), payload);
  }
}
