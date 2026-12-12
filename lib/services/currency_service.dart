import 'api_client.dart';
import 'api_config.dart';
import 'api_exception.dart';

/// Talks to Frankfurter (no key needed).
/// Frankfurter only knows about 30 major currencies (no TND, no MAD...).
class CurrencyService {
  CurrencyService({ApiClient? client}) : _api = client ?? ApiClient();

  final ApiClient _api;
  static const String _apiName = 'Frankfurter';

  /// Supported currencies, loaded once then kept in memory.
  Map<String, String>? _supported;

  Future<Map<String, String>> fetchSupportedCurrencies() async {
    final cached = _supported;
    if (cached != null) return cached;

    final json = await _api.getJson(ApiConfig.currenciesUri(), apiName: _apiName);
    if (json is! Map<String, dynamic>) {
      throw const ApiException(
          ApiErrorType.badResponse, 'Frankfurter: unexpected currency list.');
    }
    final supported = json.map((code, name) => MapEntry(code, '$name'));
    _supported = supported;
    return supported;
  }

  /// How much 1 [from] is worth in [to].
  Future<double> fetchRate(String from, String to) async {
    if (from == to) return 1;

    // We check the list first so we never send a request that
    // we already know will fail.
    final supported = await fetchSupportedCurrencies();
    for (final code in [from, to]) {
      if (!supported.containsKey(code)) {
        throw ApiException(ApiErrorType.unsupportedCurrency,
            '$code is not supported by Frankfurter.');
      }
    }

    try {
      final json = await _api.getJson(ApiConfig.latestRateUri(from, to),
          apiName: _apiName);
      return _readRate(json, from, to);
    } on ApiException catch (e) {
      // Frankfurter answers 404 for a currency it does not know.
      if (e.type == ApiErrorType.notFound) {
        throw ApiException(ApiErrorType.unsupportedCurrency,
            'No exchange rate between $from and $to.');
      }
      rethrow;
    }
  }

  /// Reads `rates[to]` from {"base":"EUR","rates":{"USD":1.08}}.
  double _readRate(dynamic json, String from, String to) {
    final rates = json is Map<String, dynamic> ? json['rates'] : null;
    final rate = rates is Map ? rates[to] : null;
    if (rate is! num) {
      throw ApiException(ApiErrorType.unsupportedCurrency,
          'No exchange rate between $from and $to.');
    }
    return rate.toDouble();
  }
}
