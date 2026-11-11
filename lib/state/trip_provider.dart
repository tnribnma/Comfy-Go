import 'package:flutter/foundation.dart';
import '../data/models/activity.dart';
import '../data/models/trip.dart';
import '../data/services/trip_repository.dart';

class TripProvider extends ChangeNotifier {
  TripProvider(this._repository);

  final TripRepository _repository;

  List<Trip> _trips = [];
  String? _email;
  bool _loading = false;

  bool get loading => _loading;
  bool get isEmpty => _trips.isEmpty;
  String? get userEmail => _email;

  List<Trip> get trips {
    final list = [..._trips];
    list.sort((a, b) {
      final aPast = a.isPast ? 1 : 0;
      final bPast = b.isPast ? 1 : 0;
      if (aPast != bPast) return aPast - bPast;
      return a.startDate.compareTo(b.startDate);
    });
    return list;
  }

  List<Trip> get upcoming => trips.where((t) => !t.isPast).toList();
  List<Trip> get past => trips.where((t) => t.isPast).toList();
  int get totalActivities =>
      _trips.fold(0, (sum, trip) => sum + trip.activities.length);

  Trip? byId(String id) {
    for (final trip in _trips) {
      if (trip.id == id) return trip;
    }
    return null;
  }

  Future<void> syncUser(String? email) async {
    if (_email == email) return;

    _email = email;
    if (email == null) {
      _trips = [];
      _loading = false;
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();
    final loaded = await _repository.load(email);
    if (_email != email) return;
    _trips = loaded;
    _loading = false;
    notifyListeners();
  }

  Future<Trip> addTrip(Trip trip) async {
    _trips = [..._trips, trip];
    notifyListeners();
    await _persist();
    return trip;
  }

  Future<void> updateTrip(Trip trip) async {
    _trips = [
      for (final existing in _trips)
        if (existing.id == trip.id) trip else existing,
    ];
    notifyListeners();
    await _persist();
  }

  Future<void> deleteTrip(String id) async {
    _trips = _trips.where((trip) => trip.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> addActivity(String tripId, Activity activity) async {
    final trip = byId(tripId);
    if (trip == null) return;
    await updateTrip(trip.copyWith(activities: [...trip.activities, activity]));
  }

  Future<void> updateActivity(String tripId, Activity activity) async {
    final trip = byId(tripId);
    if (trip == null) return;
    await updateTrip(
      trip.copyWith(
        activities: [
          for (final existing in trip.activities)
            if (existing.id == activity.id) activity else existing,
        ],
      ),
    );
  }

  Future<void> deleteActivity(String tripId, String activityId) async {
    final trip = byId(tripId);
    if (trip == null) return;
    await updateTrip(
      trip.copyWith(
        activities: trip.activities
            .where((activity) => activity.id != activityId)
            .toList(),
      ),
    );
  }

  Future<void> _persist() async {
    final email = _email;
    if (email == null) return;
    await _repository.save(email, _trips);
  }
}
