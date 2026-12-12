import '../models/country.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'api_exception.dart';

/// Talks to REST Countries v5.
class CountryService {
  CountryService({ApiClient? client, String? apiKey})
      : _api = client ?? ApiClient(),
        _apiKey = apiKey ?? ApiConfig.restCountriesKey;

  final ApiClient _api;
  final String _apiKey;

  static const String _apiName = 'REST Countries';

  /// Safety net: ~250 countries = 3 pages. We never loop forever.
  static const int _maxPages = 5;

  /// Loads every country, page by page (offset 0, 100, 200),
  /// until `data.meta.more` is false.
  Future<List<Country>> fetchAllCountries() async {
    // No key: we stop here instead of sending a request that would
    // fail with a 401 (failed requests count against the account).
    if (_apiKey.isEmpty) {
      throw const ApiException(
        ApiErrorType.invalidKey,
        'No API key. Run the app with --dart-define=RC_API_KEY=your_key',
      );
    }

    final countries = <Country>[];
    var offset = 0;

    for (var page = 0; page < _maxPages; page++) {
      final json = await _api.getJson(
        ApiConfig.countriesUri(offset: offset),
        apiName: _apiName,
        headers: {'Authorization': 'Bearer $_apiKey'},
      );

      final data = json is Map<String, dynamic> ? json['data'] : null;
      if (data is! Map<String, dynamic> || data['objects'] is! List) {
        throw const ApiException(ApiErrorType.badResponse,
            'REST Countries answered in an unexpected format.');
      }

      final objects = data['objects'] as List;
      countries.addAll(
        objects.whereType<Map<String, dynamic>>().map(Country.fromJson),
      );

      final meta = data['meta'];
      final hasMore = meta is Map && meta['more'] == true;
      if (!hasMore) break;
      offset += ApiConfig.countriesPageSize;
    }

    if (countries.isEmpty) {
      throw const ApiException(
          ApiErrorType.emptyResult, 'REST Countries returned no country.');
    }
    return countries;
  }
}
