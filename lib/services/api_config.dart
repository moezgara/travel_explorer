/// All the URLs and the API key in one place.
class ApiConfig {
  ApiConfig._();

  /// Read at compile time from:
  /// flutter run --dart-define=RC_API_KEY=your_key
  /// The key is never written in the code, so it is never committed.
  static const String restCountriesKey = String.fromEnvironment('RC_API_KEY');

  /// Free plan: max 100 countries per request.
  static const int countriesPageSize = 100;

  static const String _countryFields = 'names.common,codes.alpha_2,flag.url_png,'
      'capitals,region,population,currencies,coordinates,area.kilometers';

  static Uri countriesUri({required int offset}) => Uri.https(
        'api.restcountries.com',
        '/countries/v5',
        {
          'limit': '$countriesPageSize',
          'offset': '$offset',
          'response_fields': _countryFields,
        },
      );

  static Uri weatherUri(double lat, double lng) => Uri.https(
        'api.open-meteo.com',
        '/v1/forecast',
        {
          'latitude': '$lat',
          'longitude': '$lng',
          'current_weather': 'true',
        },
      );

  static Uri latestRateUri(String from, String to) => Uri.https(
        'api.frankfurter.dev',
        '/v1/latest',
        {'from': from, 'to': to},
      );

  static Uri currenciesUri() =>
      Uri.https('api.frankfurter.dev', '/v1/currencies');
}
