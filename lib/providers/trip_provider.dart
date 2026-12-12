import 'package:flutter/foundation.dart';

import '../models/trip.dart';
import '../services/storage_service.dart';

/// Holds the planned trips and saves them after every change.
class TripProvider extends ChangeNotifier {
  TripProvider(this._storage);

  final StorageService _storage;
  List<Trip> _trips = [];

  /// Sorted by start date, the next trip first.
  List<Trip> get trips =>
      List.unmodifiable([..._trips]..sort((a, b) => a.startDate.compareTo(b.startDate)));

  Future<void> init() async {
    _trips = await _storage.loadTrips();
    notifyListeners();
  }

  /// Adds a new trip, or replaces the one with the same id (edit).
  Future<void> saveTrip(Trip trip) async {
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index == -1) {
      _trips.add(trip);
    } else {
      _trips[index] = trip;
    }
    notifyListeners();
    await _storage.saveTrips(_trips);
  }

  Future<void> deleteTrip(String id) async {
    _trips.removeWhere((t) => t.id == id);
    notifyListeners();
    await _storage.saveTrips(_trips);
  }
}
