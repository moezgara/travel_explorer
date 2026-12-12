import '../models/weather.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'api_exception.dart';

/// Talks to Open-Meteo (no key needed).
class WeatherService {
  WeatherService({ApiClient? client}) : _api = client ?? ApiClient();

  final ApiClient _api;

  Future<Weather> fetchCurrentWeather(double lat, double lng) async {
    final json = await _api.getJson(
      ApiConfig.weatherUri(lat, lng),
      apiName: 'Open-Meteo',
    );
    if (json is! Map<String, dynamic> || json['current_weather'] is! Map) {
      throw const ApiException(
          ApiErrorType.badResponse, 'Open-Meteo returned no current weather.');
    }
    return Weather.fromJson(json);
  }
}
