import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../services/api_exception.dart';
import '../services/currency_service.dart';
import '../services/weather_service.dart';

/// Data from the second APIs, chained from a country:
/// - weather (Open-Meteo) from coordinates.lat/lng
/// - exchange rates (Frankfurter) from currencies[0].code
///
/// Results are kept in maps, so opening the same country twice
/// does not send the same request twice.
class TravelInfoProvider extends ChangeNotifier {
  TravelInfoProvider({
    required WeatherService weatherService,
    required CurrencyService currencyService,
  })  : _weatherService = weatherService,
        _currencyService = currencyService;

  final WeatherService _weatherService;
  final CurrencyService _currencyService;

  // ---------- Weather, by country code ----------

  final Map<String, Weather> _weather = {};
  final Set<String> _weatherLoading = {};
  final Map<String, ApiException> _weatherErrors = {};

  Weather? weatherFor(String code) => _weather[code];
  bool isWeatherLoading(String code) => _weatherLoading.contains(code);
  ApiException? weatherErrorFor(String code) => _weatherErrors[code];

  Future<void> loadWeather(Country country, {bool force = false}) async {
    final code = country.code;
    if (_weatherLoading.contains(code)) return;
    if (!force && _weather.containsKey(code)) return;

    final lat = country.lat;
    final lng = country.lng;
    if (lat == null || lng == null) {
      _weatherErrors[code] = const ApiException(
          ApiErrorType.emptyResult, 'No coordinates for this country.');
      notifyListeners();
      return;
    }

    _weatherLoading.add(code);
    _weatherErrors.remove(code);
    notifyListeners();
    try {
      _weather[code] = await _weatherService.fetchCurrentWeather(lat, lng);
    } on ApiException catch (e) {
      _weatherErrors[code] = e;
    } finally {
      _weatherLoading.remove(code);
      notifyListeners();
    }
  }

  // ---------- Exchange rates, by "FROM-TO" ----------

  final Map<String, double> _rates = {};
  final Set<String> _rateLoading = {};
  final Map<String, ApiException> _rateErrors = {};

  static String _key(String from, String to) => '$from-$to';

  double? rate(String from, String to) =>
      from == to ? 1 : _rates[_key(from, to)];
  bool isRateLoading(String from, String to) =>
      _rateLoading.contains(_key(from, to));
  ApiException? rateError(String from, String to) =>
      _rateErrors[_key(from, to)];

  /// Converts [amount] from one currency to another.
  /// Returns null while the rate is unknown.
  double? convert(double amount, String from, String to) {
    final r = rate(from, to);
    return r == null ? null : amount * r;
  }

  Future<void> loadRate(String from, String to, {bool force = false}) async {
    if (from == to) return;
    final key = _key(from, to);
    if (_rateLoading.contains(key)) return;
    if (!force && (_rates.containsKey(key) || _rateErrors.containsKey(key))) {
      return;
    }

    _rateLoading.add(key);
    _rateErrors.remove(key);
    notifyListeners();
    try {
      _rates[key] = await _currencyService.fetchRate(from, to);
    } on ApiException catch (e) {
      _rateErrors[key] = e;
    } finally {
      _rateLoading.remove(key);
      notifyListeners();
    }
  }
}
