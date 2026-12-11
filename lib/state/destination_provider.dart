import 'package:flutter/foundation.dart';
import '../data/models/destination.dart';
import '../data/services/api_client.dart';
import '../data/services/destination_repository.dart';

class DestinationProvider extends ChangeNotifier {
  DestinationProvider(this._repository);

  final DestinationRepository _repository;

  String _query = '';
  String _category = 'All';
  String _division = 'All';
  bool _loading = true;
  String? _error;

  String get query => _query;
  String get category => _category;
  String get division => _division;
  bool get loading => _loading;
  String? get error => _error;
  List<String> get categories => DestinationRepository.categories;
  List<String> get divisions => DestinationRepository.divisions;
  List<Destination> get all => _repository.all();

  List<Destination> get results => _repository.search(
    query: _query,
    category: _category,
    division: _division,
  );

  /// The best-rated places in the current division and category.
  List<Destination> get featured => results.take(5).toList();

  bool get hasFilters =>
      _query.trim().isNotEmpty || _category != 'All' || _division != 'All';

  Destination? byId(String id) => _repository.byId(id);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.load();
    } on ApiException catch (error) {
      _error = error.message;
    } catch (_) {
      _error = 'The destination catalog could not be loaded.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => load();

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setCategory(String value) {
    if (_category == value) return;
    _category = value;
    notifyListeners();
  }

  void setDivision(String value) {
    if (_division == value) return;
    _division = value;
    notifyListeners();
  }

  void clearSearch() {
    _query = '';
    _category = 'All';
    _division = 'All';
    notifyListeners();
  }
}
