import '../models/activity.dart';
import '../models/trip.dart';
import 'api_client.dart';

class TripRepository {
  TripRepository(this._api);

  final ApiClient _api;

  Future<List<Trip>> load() async {
    final json = await _api.get('/api/trips');
    if (json is! List) return [];
    return json
        .whereType<Map<String, dynamic>>()
        .map(Trip.fromJson)
        .toList();
  }

  Future<Trip> create(Trip trip) async {
    final json = await _api.post('/api/trips', body: _tripBody(trip));
    return _readTrip(json);
  }

  Future<Trip> update(Trip trip) async {
    final json = await _api.patch('/api/trips/${trip.id}', body: _tripBody(trip));
    return _readTrip(json);
  }

  Future<void> delete(String tripId) async {
    await _api.delete('/api/trips/$tripId');
  }

  Future<Trip> generateItinerary(String tripId) async {
    final json = await _api.post('/api/trips/$tripId/itinerary');
    return _readTrip(json);
  }

  Future<Activity> addActivity(String tripId, Activity activity) async {
    final json = await _api.post(
      '/api/trips/$tripId/activities',
      body: _activityBody(activity),
    );
    return _readActivity(json);
  }

  Future<Activity> updateActivity(
    String tripId,
    Activity activity,
  ) async {
    final json = await _api.patch(
      '/api/trips/$tripId/activities/${activity.id}',
      body: _activityBody(activity),
    );
    return _readActivity(json);
  }

  Future<void> deleteActivity(String tripId, String activityId) async {
    await _api.delete('/api/trips/$tripId/activities/$activityId');
  }

  Map<String, dynamic> _tripBody(Trip trip) => {
    'id': trip.id,
    'title': trip.title,
    'destinationId': trip.destinationId,
    'destinationName': trip.destinationName,
    'destinationCountry': trip.destinationCountry,
    'startDate': trip.startDate.toIso8601String(),
    'endDate': trip.endDate.toIso8601String(),
    'notes': trip.notes,
    'gradientIndex': trip.gradientIndex,
    'status': trip.status,
    'checklist': trip.checklist.map((item) => item.toJson()).toList(),
    'journal': trip.journal.map((entry) => entry.toJson()).toList(),
  };

  Map<String, dynamic> _activityBody(Activity activity) => {
    'id': activity.id,
    'title': activity.title,
    'date': activity.date.toIso8601String(),
    'location': activity.location,
    'category': activity.category,
    'time': activity.toJson()['time'],
    'notes': activity.notes,
  };

  Trip _readTrip(dynamic json) {
    if (json is! Map<String, dynamic>) {
      throw ApiException('The server sent an unexpected trip response.');
    }
    return Trip.fromJson(json);
  }

  Activity _readActivity(dynamic json) {
    if (json is! Map<String, dynamic>) {
      throw ApiException('The server sent an unexpected activity response.');
    }
    return Activity.fromJson(json);
  }
}
