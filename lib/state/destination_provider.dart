import 'package:flutter/foundation.dart';
import '../data/models/destination.dart';
import '../data/services/destination_repository.dart';

class DestinationProvider extends ChangeNotifier {
  DestinationProvider(this._repository);

  final DestinationRepository _repository;

  String _query = '';
  String _category = 'All';

  String get query => _query;
  String get category => _category;
  List<String> get categories => DestinationRepository.categories;
  List<Destination> get featured => _repository.featured();
  List<Destination> get all => _repository.all();

  List<Destination> get results =>
      _repository.search(query: _query, category: _category);

  bool get hasFilters => _query.trim().isNotEmpty || _category != 'All';

  Destination? byId(String id) => _repository.byId(id);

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

  void clearSearch() {
    _query = '';
    _category = 'All';
    notifyListeners();
  }
}
