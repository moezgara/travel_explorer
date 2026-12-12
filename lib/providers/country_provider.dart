import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/country_service.dart';
import '../services/storage_service.dart';

/// Sort options of the Explore screen.
/// To add "sort by area": add a value here and a case in [_sort].
enum SortOption {
  name('Name'),
  population('Population');

  const SortOption(this.label);
  final String label;
}

/// Holds the country list, the search/filter/sort state and the favorites.
class CountryProvider extends ChangeNotifier {
  CountryProvider({
    required CountryService service,
    required StorageService storage,
  })  : _service = service,
        _storage = storage;

  final CountryService _service;
  final StorageService _storage;

  static const String allRegions = 'All';

  /// The list is reused for 12 hours: hot restarts and app restarts
  /// do not spend the 1,000 requests/month quota.
  static const Duration _cacheMaxAge = Duration(hours: 12);

  List<Country> _countries = [];
  bool _isLoading = false;
  ApiException? _error;
  bool _showingCachedData = false;
  DateTime? _lastUpdated;

  String _query = '';
  String _region = allRegions;
  SortOption _sortOption = SortOption.name;

  Set<String> _favoriteCodes = {};

  // ---------- Getters read by the screens ----------

  bool get isLoading => _isLoading;
  ApiException? get error => _error;
  bool get hasCountries => _countries.isNotEmpty;

  /// True when the API failed and we show the saved list instead.
  bool get showingCachedData => _showingCachedData;
  DateTime? get lastUpdated => _lastUpdated;

  String get query => _query;
  String get region => _region;
  SortOption get sortOption => _sortOption;

  /// "All" + every region found in the data, sorted.
  List<String> get regions {
    final found = _countries
        .map((c) => c.region)
        .where((r) => r.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return [allRegions, ...found];
  }

  /// The list shown in the grid: search + region filter + sort.
  List<Country> get visibleCountries {
    final q = _query.trim().toLowerCase();
    final result = _countries.where((country) {
      final matchesRegion = _region == allRegions || country.region == _region;
      final matchesQuery = q.isEmpty ||
          country.name.toLowerCase().contains(q) ||
          country.capital.toLowerCase().contains(q);
      return matchesRegion && matchesQuery;
    }).toList();
    _sort(result);
    return result;
  }

  List<Country> get favoriteCountries => _countries
      .where((c) => _favoriteCodes.contains(c.code))
      .toList()
    ..sort((a, b) => a.name.compareTo(b.name));

  /// All countries sorted by name (used by the trip form).
  List<Country> get allCountriesByName =>
      [..._countries]..sort((a, b) => a.name.compareTo(b.name));

  bool isFavorite(String code) => _favoriteCodes.contains(code);

  Country? countryByCode(String code) {
    for (final country in _countries) {
      if (country.code == code) return country;
    }
    return null;
  }

  // ---------- Actions ----------

  /// Called once, when the provider is created in main.dart.
  Future<void> init() async {
    _favoriteCodes = await _storage.loadFavorites();
    notifyListeners();
    await loadCountries();
  }

  /// Loads the list. Uses the saved copy when it is recent enough,
  /// unless [forceRefresh] is true (pull to refresh).
  Future<void> loadCountries({bool forceRefresh = false}) async {
    if (_isLoading) return; // avoid two loads at the same time
    _isLoading = true;
    _error = null;
    notifyListeners();

    final cache = await _storage.loadCountriesCache();

    if (!forceRefresh &&
        cache != null &&
        DateTime.now().difference(cache.savedAt) < _cacheMaxAge) {
      _countries = cache.countries;
      _lastUpdated = cache.savedAt;
      _showingCachedData = false;
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final fresh = await _service.fetchAllCountries();
      _countries = fresh;
      _lastUpdated = DateTime.now();
      _showingCachedData = false;
      await _storage.saveCountriesCache(fresh);
    } on ApiException catch (e) {
      _error = e;
      // Offline mode: if we have an old list, we still show it.
      if (cache != null) {
        _countries = cache.countries;
        _lastUpdated = cache.savedAt;
        _showingCachedData = true;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadCountries(forceRefresh: true);

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setRegion(String value) {
    _region = value;
    notifyListeners();
  }

  void setSortOption(SortOption value) {
    _sortOption = value;
    notifyListeners();
  }

  /// One call updates every screen that watches this provider
  /// (Explore, Detail, My Trips), then saves to the phone.
  Future<void> toggleFavorite(String code) async {
    if (!_favoriteCodes.remove(code)) {
      _favoriteCodes.add(code);
    }
    notifyListeners();
    await _storage.saveFavorites(_favoriteCodes);
  }

  void _sort(List<Country> list) {
    switch (_sortOption) {
      case SortOption.name:
        list.sort((a, b) => a.name.compareTo(b.name));
      case SortOption.population:
        list.sort((a, b) => b.population.compareTo(a.population));
    }
  }
}
