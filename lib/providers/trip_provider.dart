import 'package:material_ui/material_ui.dart';

import '../models/itinerary_item.dart';
import '../models/trip.dart';
import '../services/json_storage_service.dart';
import '../utils/constants.dart';

class TripProvider extends ChangeNotifier {
  TripProvider({
    required JsonStorageService storage,
    List<Trip>? initialTrips,
    List<ItineraryItem>? initialItinerary,
  }) : _storage = storage,
       _trips = List<Trip>.unmodifiable(initialTrips ?? <Trip>[]),
       _itinerary = List<ItineraryItem>.unmodifiable(
         initialItinerary ?? <ItineraryItem>[],
       );

  final JsonStorageService _storage;
  List<Trip> _trips;
  List<ItineraryItem> _itinerary;

  List<Trip> get trips {
    final List<Trip> sorted = List<Trip>.of(_trips);
    sorted.sort((Trip a, Trip b) => a.startDate.compareTo(b.startDate));
    return sorted;
  }

  List<Trip> search(String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return trips;
    return trips
        .where(
          (Trip t) =>
              t.name.toLowerCase().contains(q) ||
              t.destination.toLowerCase().contains(q),
        )
        .toList();
  }

  List<Trip> withStatus(
    TripStatus status, {
    DateTime? today,
    String query = '',
  }) {
    final DateTime day = today ?? DateTime.now();
    return search(query).where((Trip t) => t.statusOn(day) == status).toList();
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
    _itinerary = List<ItineraryItem>.unmodifiable(
      _itinerary.where((ItineraryItem i) => i.tripId != id),
    );
    notifyListeners();
    await _saveTrips();
    await _saveItinerary();
  }

  List<ItineraryItem> itineraryFor(int tripId) {
    final List<ItineraryItem> items = _itinerary
        .where((ItineraryItem i) => i.tripId == tripId)
        .toList();
    items.sort((ItineraryItem a, ItineraryItem b) {
      final int byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      final int byTime = a.startTime.compareTo(b.startTime);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
    return items;
  }

  Map<DateTime, List<ItineraryItem>> itineraryByDate(int tripId) {
    final Map<DateTime, List<ItineraryItem>> days =
        <DateTime, List<ItineraryItem>>{};
    for (final ItineraryItem item in itineraryFor(tripId)) {
      days.putIfAbsent(item.date, () => <ItineraryItem>[]).add(item);
    }
    return days;
  }

  ItineraryItem? activityById(int id) {
    for (final ItineraryItem item in _itinerary) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<ItineraryItem> addActivity({
    required int tripId,
    required String title,
    required DateTime date,
    required String startTime,
    String? endTime,
    String note = '',
  }) async {
    final int nextId =
        _itinerary.fold(
          0,
          (int max, ItineraryItem i) => i.id > max ? i.id : max,
        ) +
        1;
    final ItineraryItem item = ItineraryItem(
      id: nextId,
      tripId: tripId,
      title: title,
      date: date,
      startTime: startTime,
      endTime: endTime,
      note: note,
    );
    _itinerary = List<ItineraryItem>.unmodifiable(<ItineraryItem>[
      ..._itinerary,
      item,
    ]);
    notifyListeners();
    await _saveItinerary();
    return item;
  }

  Future<void> updateActivity(ItineraryItem updated) async {
    _itinerary = List<ItineraryItem>.unmodifiable(
      _itinerary.map((ItineraryItem i) => i.id == updated.id ? updated : i),
    );
    notifyListeners();
    await _saveItinerary();
  }

  Future<void> deleteActivity(int id) async {
    _itinerary = List<ItineraryItem>.unmodifiable(
      _itinerary.where((ItineraryItem i) => i.id != id),
    );
    notifyListeners();
    await _saveItinerary();
  }

  Future<void> _saveTrips() => _storage.write(
    AppConstants.tripsFile,
    _trips.map((Trip t) => t.toJson()).toList(),
  );

  Future<void> _saveItinerary() => _storage.write(
    AppConstants.itineraryFile,
    _itinerary.map((ItineraryItem i) => i.toJson()).toList(),
  );

  static Future<List<ItineraryItem>> loadItinerary(
    JsonStorageService storage,
  ) async {
    final Object? json = await storage.read(AppConstants.itineraryFile);
    if (json is! List<dynamic>) return <ItineraryItem>[];
    return json
        .map((dynamic i) => ItineraryItem.fromJson(i as Map<String, dynamic>))
        .toList();
  }

  static Future<List<Trip>> loadTrips(JsonStorageService storage) async {
    final Object? json = await storage.read(AppConstants.tripsFile);
    if (json is! List<dynamic>) return <Trip>[];
    return json
        .map((dynamic t) => Trip.fromJson(t as Map<String, dynamic>))
        .toList();
  }
}
