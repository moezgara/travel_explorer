import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/country.dart';
import '../models/trip.dart';

/// Everything saved on the phone, with shared_preferences.
/// shared_preferences only stores simple types (String, bool,
/// `List<String>`...), so objects are saved as JSON strings.
class StorageService {
  static const String _favoritesKey = 'favorites';
  static const String _tripsKey = 'trips';
  static const String _countriesKey = 'countries_cache';
  static const String _countriesTimeKey = 'countries_cache_time';
  static const String _darkModeKey = 'dark_mode';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // ---------- Favorites (a list of country codes) ----------

  Future<Set<String>> loadFavorites() async {
    final prefs = await _prefs;
    return (prefs.getStringList(_favoritesKey) ?? const []).toSet();
  }

  Future<void> saveFavorites(Set<String> codes) async {
    final prefs = await _prefs;
    await prefs.setStringList(_favoritesKey, codes.toList());
  }

  // ---------- Trips ----------

  Future<List<Trip>> loadTrips() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_tripsKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((item) => Trip.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Corrupted data: better an empty list than a crash at startup.
      return [];
    }
  }

  Future<void> saveTrips(List<Trip> trips) async {
    final prefs = await _prefs;
    final raw = jsonEncode(trips.map((t) => t.toJson()).toList());
    await prefs.setString(_tripsKey, raw);
  }

  // ---------- Offline cache of the country list (bonus) ----------

  Future<({List<Country> countries, DateTime savedAt})?>
      loadCountriesCache() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_countriesKey);
    final time = prefs.getInt(_countriesTimeKey);
    if (raw == null || time == null) return null;
    try {
      final list = jsonDecode(raw) as List;
      final countries = list
          .map((item) => Country.fromJson(item as Map<String, dynamic>))
          .toList();
      return (
        countries: countries,
        savedAt: DateTime.fromMillisecondsSinceEpoch(time),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCountriesCache(List<Country> countries) async {
    final prefs = await _prefs;
    final raw = jsonEncode(countries.map((c) => c.toJson()).toList());
    await prefs.setString(_countriesKey, raw);
    await prefs.setInt(
        _countriesTimeKey, DateTime.now().millisecondsSinceEpoch);
  }

  // ---------- Theme (bonus) ----------

  Future<bool> loadDarkMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_darkModeKey) ?? false;
  }

  Future<void> saveDarkMode(bool isDark) async {
    final prefs = await _prefs;
    await prefs.setBool(_darkModeKey, isDark);
  }
}
