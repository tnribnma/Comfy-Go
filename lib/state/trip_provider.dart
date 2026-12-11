import 'package:flutter/foundation.dart';
import '../data/models/activity.dart';
import '../data/models/trip.dart';
import '../data/services/api_client.dart';
import '../data/services/trip_repository.dart';

class TripProvider extends ChangeNotifier {
  TripProvider(this._repository);

  final TripRepository _repository;

  List<Trip> _trips = [];
  String? _email;
  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  bool get isEmpty => _trips.isEmpty;
  String? get error => _error;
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
      _error = null;
      notifyListeners();
      return;
    }

    await refresh();
  }

  Future<void> refresh() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _trips = await _repository.load();
    } on ApiException catch (error) {
      _error = error.message;
    } catch (_) {
      _error = 'Your trips could not be loaded.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> addTrip(Trip trip) async {
    return _mutate(() async {
      final created = await _repository.create(trip);
      _trips = [..._trips, created];
    });
  }

  Future<bool> updateTrip(Trip trip) async {
    return _mutate(() async {
      final updated = await _repository.update(trip);
      _trips = [
        for (final existing in _trips)
          if (existing.id == updated.id) updated else existing,
      ];
    });
  }

  Future<bool> deleteTrip(String id) async {
    return _mutate(() async {
      await _repository.delete(id);
      _trips = _trips.where((trip) => trip.id != id).toList();
    });
  }

  Future<bool> setStatus(String tripId, String status) async {
    final trip = byId(tripId);
    if (trip == null) return false;
    return _mutate(() async {
      final updated = await _repository.update(trip.copyWith(status: status));
      _replaceTrip(updated);
    });
  }

  Future<bool> updateChecklist(
    String tripId,
    List<ChecklistItem> checklist,
  ) async {
    final trip = byId(tripId);
    if (trip == null) return false;
    return _mutate(() async {
      final updated = await _repository.update(
        trip.copyWith(checklist: checklist),
      );
      _replaceTrip(updated);
    });
  }

  Future<bool> updateJournal(String tripId, List<JournalEntry> journal) async {
    final trip = byId(tripId);
    if (trip == null) return false;
    return _mutate(() async {
      final updated = await _repository.update(
        trip.copyWith(journal: journal),
      );
      _replaceTrip(updated);
    });
  }

  Future<bool> addJournalEntry(String tripId, JournalEntry entry) async {
    final trip = byId(tripId);
    if (trip == null) return false;
    return updateJournal(tripId, [...trip.journal, entry]);
  }

  Future<bool> updateJournalEntry(String tripId, JournalEntry entry) async {
    final trip = byId(tripId);
    if (trip == null) return false;
    return updateJournal(tripId, [
      for (final existing in trip.journal)
        if (existing.id == entry.id) entry else existing,
    ]);
  }

  Future<bool> deleteJournalEntry(String tripId, String entryId) async {
    final trip = byId(tripId);
    if (trip == null) return false;
    return updateJournal(
      tripId,
      trip.journal.where((entry) => entry.id != entryId).toList(),
    );
  }

  Future<bool> generateItinerary(String tripId) async {
    return _mutate(() async {
      final updated = await _repository.generateItinerary(tripId);
      _replaceTrip(updated);
    });
  }

  Future<bool> addActivity(String tripId, Activity activity) async {
    return _mutate(() async {
      final created = await _repository.addActivity(tripId, activity);
      final trip = byId(tripId);
      if (trip != null) {
        _replaceActivities(trip, [...trip.activities, created]);
      }
    });
  }

  Future<bool> updateActivity(String tripId, Activity activity) async {
    return _mutate(() async {
      final updated = await _repository.updateActivity(tripId, activity);
      final trip = byId(tripId);
      if (trip != null) {
        _replaceActivities(trip, [
          for (final existing in trip.activities)
            if (existing.id == updated.id) updated else existing,
        ]);
      }
    });
  }

  Future<bool> deleteActivity(String tripId, String activityId) async {
    return _mutate(() async {
      await _repository.deleteActivity(tripId, activityId);
      final trip = byId(tripId);
      if (trip != null) {
        _replaceActivities(
          trip,
          trip.activities
              .where((activity) => activity.id != activityId)
              .toList(),
        );
      }
    });
  }

  void _replaceTrip(Trip trip) {
    _trips = [
      for (final existing in _trips)
        if (existing.id == trip.id) trip else existing,
    ];
  }

  void _replaceActivities(Trip trip, List<Activity> activities) {
    _trips = [
      for (final existing in _trips)
        if (existing.id == trip.id)
          existing.copyWith(activities: activities)
        else
          existing,
    ];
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
