import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_explorer/services/api_client.dart';
import 'package:travel_explorer/services/api_exception.dart';
import 'package:travel_explorer/services/country_service.dart';
import 'package:travel_explorer/services/currency_service.dart';

/// Builds a fake page of REST Countries v5.
String countriesPage(List<String> codes, {required bool more}) => jsonEncode({
      'data': {
        'objects': [
          for (final code in codes)
            {
              'names': {'common': 'Country $code'},
              'codes': {'alpha_2': code},
            }
        ],
        'meta': {'more': more},
      }
    });

void main() {
  group('CountryService', () {
    test('loads every page until meta.more is false', () async {
      final offsets = <String?>[];
      final mock = MockClient((request) async {
        offsets.add(request.url.queryParameters['offset']);
        expect(request.headers['Authorization'], 'Bearer test-key');
        final offset = request.url.queryParameters['offset'];
        if (offset == '0') return http.Response(countriesPage(['FR', 'TN'], more: true), 200);
        return http.Response(countriesPage(['JP'], more: false), 200);
      });

      final service = CountryService(client: ApiClient(client: mock), apiKey: 'test-key');
      final countries = await service.fetchAllCountries();

      expect(countries.map((c) => c.code), ['FR', 'TN', 'JP']);
      expect(offsets, ['0', '100']);
    });

    test('401 becomes an invalidKey error', () async {
      final mock = MockClient((_) async => http.Response('{"errors":[]}', 401));
      final service = CountryService(client: ApiClient(client: mock), apiKey: 'bad');

      expect(
        service.fetchAllCountries(),
        throwsA(isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.invalidKey)),
      );
    });

    test('no key: no request is sent at all', () async {
      var calls = 0;
      final mock = MockClient((_) async {
        calls++;
        return http.Response('{}', 200);
      });
      final service = CountryService(client: ApiClient(client: mock), apiKey: '');

      await expectLater(service.fetchAllCountries(), throwsA(isA<ApiException>()));
      expect(calls, 0);
    });

    test('v3.1-style answer (200 but no data.objects) is detected', () async {
      final mock = MockClient((_) async => http.Response('{"message":"shut down"}', 200));
      final service = CountryService(client: ApiClient(client: mock), apiKey: 'k');

      expect(
        service.fetchAllCountries(),
        throwsA(isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.badResponse)),
      );
    });

    test('network error becomes noInternet', () async {
      final mock = MockClient((_) async => throw http.ClientException('offline'));
      final service = CountryService(client: ApiClient(client: mock), apiKey: 'k');

      expect(
        service.fetchAllCountries(),
        throwsA(isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.noInternet)),
      );
    });
  });

  group('CurrencyService', () {
    MockClient frankfurter() => MockClient((request) async {
          if (request.url.path.endsWith('/currencies')) {
            return http.Response(jsonEncode({'EUR': 'Euro', 'USD': 'US Dollar', 'JPY': 'Japanese Yen'}), 200);
          }
          return http.Response(
              jsonEncode({'base': 'EUR', 'rates': {'JPY': 160.5}}), 200);
        });

    test('returns the rate', () async {
      final service = CurrencyService(client: ApiClient(client: frankfurter()));
      expect(await service.fetchRate('EUR', 'JPY'), 160.5);
    });

    test('TND is not supported: clear error, no crash', () async {
      final service = CurrencyService(client: ApiClient(client: frankfurter()));
      expect(
        service.fetchRate('EUR', 'TND'),
        throwsA(isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.unsupportedCurrency)),
      );
    });

    test('same currency: rate 1 without any request', () async {
      final service = CurrencyService(
          client: ApiClient(client: MockClient((_) async => throw StateError('no call'))));
      expect(await service.fetchRate('EUR', 'EUR'), 1);
    });
  });
}
