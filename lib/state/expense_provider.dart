import 'package:flutter/foundation.dart';
import '../data/models/expense.dart';
import '../data/services/api_client.dart';
import '../data/services/expense_repository.dart';

class ExpenseProvider extends ChangeNotifier {
  ExpenseProvider(this._repository);

  final ExpenseRepository _repository;

  List<Expense> _expenses = [];
  String? _email;
  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  String? get error => _error;
  String? get userEmail => _email;

  List<Expense> get expenses => [..._expenses];

  List<Expense> forTrip(String tripId) =>
      _expenses.where((e) => e.tripId == tripId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  double totalForTrip(String tripId) =>
      forTrip(tripId).fold<double>(0, (sum, expense) => sum + expense.amount);

  Future<void> syncUser(String? email) async {
    if (_email == email) return;

    _email = email;
    if (email == null) {
      _expenses = [];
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
      _expenses = await _repository.load();
      _error = null;
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> addExpense(Expense expense) async {
    return _mutate(() async {
      final created = await _repository.create(expense);
      _expenses = [..._expenses, created];
    });
  }

  Future<bool> updateExpense(Expense expense) async {
    return _mutate(() async {
      final updated = await _repository.update(expense);
      _expenses = [
        for (final existing in _expenses)
          if (existing.id == updated.id) updated else existing,
      ];
    });
  }

  Future<bool> deleteExpense(String id) async {
    return _mutate(() async {
      await _repository.delete(id);
      _expenses = _expenses.where((e) => e.id != id).toList();
    });
  }

  Future<bool> _mutate(Future<void> Function() action) async {
    _error = null;
    try {
      await action();
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _error = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      notifyListeners();
      return false;
    }
  }
}
