/// The kinds of errors the UI knows how to explain.
enum ApiErrorType {
  noInternet,
  timeout,
  invalidKey, // 401
  quotaReached, // 403: account frozen (monthly quota reached)
  rateLimited, // 429: more than 20 requests in 10 seconds
  badRequest, // 400
  notFound, // 404
  serverDown, // 5xx
  emptyResult,
  unsupportedCurrency, // Frankfurter does not know this currency
  badResponse, // JSON not in the expected shape
}

/// One exception type for every API, so providers and widgets
/// handle errors the same way everywhere.
class ApiException implements Exception {
  final ApiErrorType type;
  final String message;
  final int? statusCode;

  const ApiException(this.type, this.message, {this.statusCode});

  /// Converts an HTTP status code into a clear message.
  factory ApiException.fromStatus(int statusCode, String apiName) {
    if (statusCode == 400) {
      return ApiException(ApiErrorType.badRequest,
          '$apiName rejected the request (400).', statusCode: statusCode);
    }
    if (statusCode == 401) {
      return ApiException(ApiErrorType.invalidKey,
          'Invalid or missing API key for $apiName (401).',
          statusCode: statusCode);
    }
    if (statusCode == 403) {
      return ApiException(ApiErrorType.quotaReached,
          '$apiName quota reached or account frozen (403).',
          statusCode: statusCode);
    }
    if (statusCode == 404) {
      return ApiException(ApiErrorType.notFound,
          '$apiName: resource not found (404).', statusCode: statusCode);
    }
    if (statusCode == 429) {
      return ApiException(ApiErrorType.rateLimited,
          'Too many requests to $apiName. Wait a few seconds (429).',
          statusCode: statusCode);
    }
    if (statusCode >= 500) {
      return ApiException(ApiErrorType.serverDown,
          '$apiName is down right now ($statusCode).',
          statusCode: statusCode);
    }
    return ApiException(ApiErrorType.badResponse,
        '$apiName answered with code $statusCode.',
        statusCode: statusCode);
  }

  /// Retrying a 400 or 401 gives the same error again, and failed
  /// requests can get the REST Countries account disabled.
  bool get isRetryUseful =>
      type != ApiErrorType.invalidKey &&
      type != ApiErrorType.badRequest &&
      type != ApiErrorType.unsupportedCurrency;

  @override
  String toString() => message;
}
