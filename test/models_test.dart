import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/country.dart';
import 'package:travel_explorer/models/trip.dart';
import 'package:travel_explorer/models/weather.dart';

/// Same shape as one item of data.objects in REST Countries v5.
final Map<String, dynamic> tunisiaJson = {
  'names': {'common': 'Tunisia'},
  'codes': {'alpha_2': 'TN'},
  'flag': {'url_png': 'https://flags.restcountries.com/v5/w320/tn.png'},
  'capitals': [
    {'name': 'Tunis', 'primary': true}
  ],
  'region': 'Africa',
  'population': 11818619,
  'currencies': [
    {'code': 'TND', 'name': 'Tunisian dinar', 'symbol': 'د.ت'}
  ],
  'coordinates': {'lat': 34, 'lng': 9},
  'area': {'kilometers': 163610},
};

void main() {
  group('Country.fromJson', () {
    test('reads every field we use', () {
      final c = Country.fromJson(tunisiaJson);
      expect(c.code, 'TN');
      expect(c.name, 'Tunisia');
      expect(c.capital, 'Tunis');
      expect(c.region, 'Africa');
      expect(c.population, 11818619);
      expect(c.area, 163610);
      expect(c.lat, 34.0); // int in JSON -> double in Dart
      expect(c.lng, 9.0);
      expect(c.currencyCode, 'TND');
      expect(c.hasCoordinates, isTrue);
    });

    test('does not crash when fields are missing (Antarctica-like)', () {
      final c = Country.fromJson({
        'names': {'common': 'Antarctica'},
        'codes': {'alpha_2': 'aq'},
        'capitals': [],
        'currencies': [],
      });
      expect(c.code, 'AQ');
      expect(c.capital, '');
      expect(c.currencyCode, isNull);
      expect(c.population, 0);
      expect(c.hasCoordinates, isFalse);
      expect(c.flagUrl, 'https://flags.restcountries.com/v5/w320/aq.png');
    });

    test('picks the primary capital', () {
      final c = Country.fromJson({
        ...tunisiaJson,
        'capitals': [
          {'name': 'Bloemfontein'},
          {'name': 'Pretoria', 'primary': true},
        ],
      });
      expect(c.capital, 'Pretoria');
    });

    test('toJson then fromJson gives the same country (offline cache)', () {
      final original = Country.fromJson(tunisiaJson);
      final copy = Country.fromJson(original.toJson());
      expect(copy.name, original.name);
      expect(copy.capital, original.capital);
      expect(copy.population, original.population);
      expect(copy.currencyCode, original.currencyCode);
      expect(copy.lat, original.lat);
      expect(copy, original); // == compares the code
    });
  });

  group('Trip', () {
    final trip = Trip(
      id: '1',
      countryCode: 'JP',
      countryName: 'Japan',
      flagUrl: '',
      currencyCode: 'JPY',
      startDate: DateTime(2027, 3, 1),
      endDate: DateTime(2027, 3, 10),
      dailyBudget: 80,
    );

    test('counts first and last day', () {
      expect(trip.days, 10);
      expect(Trip.countDays(DateTime(2027, 1, 1), DateTime(2027, 1, 1)), 1);
    });

    test('is not fooled by a daylight-saving change', () {
      // Europe changes time on the last Sunday of March.
      expect(Trip.countDays(DateTime(2027, 3, 27), DateTime(2027, 3, 29)), 3);
    });

    test('total budget = daily budget x days', () {
      expect(trip.totalBudget, 800);
    });

    test('survives a JSON round trip (shared_preferences)', () {
      final copy = Trip.fromJson(trip.toJson());
      expect(copy.countryName, 'Japan');
      expect(copy.startDate, trip.startDate);
      expect(copy.days, 10);
      expect(copy.budgetCurrency, 'EUR');
    });
  });

  group('Weather.fromJson', () {
    test('reads current_weather', () {
      final w = Weather.fromJson({
        'current_weather': {
          'temperature': 18.4,
          'windspeed': 12,
          'weathercode': 61,
          'is_day': 1,
        }
      });
      expect(w.temperature, 18.4);
      expect(w.windSpeed, 12.0);
      expect(w.description, 'Rain');
      expect(w.isDay, isTrue);
    });
  });
}
