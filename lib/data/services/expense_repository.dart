import '../models/expense.dart';
import 'api_client.dart';

class ExpenseRepository {
  ExpenseRepository(this._api);

  final ApiClient _api;

  Future<List<Expense>> load() async {
    final json = await _api.get('/api/expenses');
    if (json is! List) return [];
    return json
        .whereType<Map<String, dynamic>>()
        .map(Expense.fromJson)
        .toList();
  }

  Future<Expense> create(Expense expense) async {
    final json = await _api.post('/api/expenses', body: _body(expense));
    return _read(json);
  }

  Future<Expense> update(Expense expense) async {
    final json = await _api.patch(
      '/api/expenses/${expense.id}',
      body: _body(expense),
    );
    return _read(json);
  }

  Future<void> delete(String expenseId) async {
    await _api.delete('/api/expenses/$expenseId');
  }

  Map<String, dynamic> _body(Expense expense) => {
    'id': expense.id,
    'tripId': expense.tripId,
    'title': expense.title,
    'amount': expense.amount,
    'date': expense.date.toIso8601String(),
    'category': expense.category,
    'notes': expense.notes,
  };

  Expense _read(dynamic json) {
    if (json is! Map<String, dynamic>) {
      throw ApiException('The server sent an unexpected expense response.');
    }
    return Expense.fromJson(json);
  }
}
