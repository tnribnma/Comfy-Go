import 'package:flutter/foundation.dart';
import '../data/models/expense.dart';
import '../data/services/expense_repository.dart';

class ExpenseProvider extends ChangeNotifier {
  ExpenseProvider(this._repository);

  final ExpenseRepository _repository;

  List<Expense> _expenses = [];
  String? _email;
  bool _loading = false;

  bool get loading => _loading;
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
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();
    final loaded = await _repository.load(email);
    if (_email != email) return;
    _expenses = loaded;
    _loading = false;
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    _expenses = [..._expenses, expense];
    notifyListeners();
    await _persist();
  }

  Future<void> updateExpense(Expense expense) async {
    _expenses = [
      for (final existing in _expenses)
        if (existing.id == expense.id) expense else existing,
    ];
    notifyListeners();
    await _persist();
  }

  Future<void> deleteExpense(String id) async {
    _expenses = _expenses.where((e) => e.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final email = _email;
    if (email == null) return;
    await _repository.save(email, _expenses);
  }
}
