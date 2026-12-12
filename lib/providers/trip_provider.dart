import 'package:material_ui/material_ui.dart';

import '../models/trip.dart';
import '../services/json_storage_service.dart';
import '../utils/constants.dart';

class TripProvider extends ChangeNotifier {
  TripProvider({required JsonStorageService storage, List<Trip>? initialTrips})
    : _storage = storage,
      _trips = List<Trip>.unmodifiable(initialTrips ?? <Trip>[]);

  final JsonStorageService _storage;
  List<Trip> _trips;

  List<Trip> get trips {
    final List<Trip> sorted = List<Trip>.of(_trips);
    sorted.sort((Trip a, Trip b) => a.startDate.compareTo(b.startDate));
    return sorted;
  }

  List<Trip> withStatus(TripStatus status, {DateTime? today}) {
    final DateTime day = today ?? DateTime.now();
    return trips.where((Trip t) => t.statusOn(day) == status).toList();
  }

  Trip? get nextTrip {
    final List<Trip> active = trips
        .where((Trip t) => t.status != TripStatus.completed)
        .toList();
    return active.isEmpty ? null : active.first;
  }

  Trip? byId(int id) {
    for (final Trip trip in _trips) {
      if (trip.id == id) return trip;
    }
    return null;
  }

  int get _nextId =>
      _trips.fold(0, (int max, Trip t) => t.id > max ? t.id : max) + 1;

  Future<Trip> addTrip({
    required String name,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required double budget,
  }) async {
    final Trip trip = Trip(
      id: _nextId,
      name: name,
      destination: destination,
      startDate: startDate,
      endDate: endDate,
      budget: budget,
    );
    _trips = List<Trip>.unmodifiable(<Trip>[..._trips, trip]);
    notifyListeners();
    await _saveTrips();
    return trip;
  }

  Future<void> updateTrip(Trip updated) async {
    _trips = List<Trip>.unmodifiable(
      _trips.map((Trip t) => t.id == updated.id ? updated : t),
    );
    notifyListeners();
    await _saveTrips();
  }

  Future<void> deleteTrip(int id) async {
    _trips = List<Trip>.unmodifiable(_trips.where((Trip t) => t.id != id));
    notifyListeners();
    await _saveTrips();
  }

  Future<void> _saveTrips() => _storage.write(
    AppConstants.tripsFile,
    _trips.map((Trip t) => t.toJson()).toList(),
  );

  static Future<List<Trip>> loadTrips(JsonStorageService storage) async {
    final Object? json = await storage.read(AppConstants.tripsFile);
    if (json is! List<dynamic>) return <Trip>[];
    return json
        .map((dynamic t) => Trip.fromJson(t as Map<String, dynamic>))
        .toList();
  }
}
