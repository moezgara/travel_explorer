import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_explorer/models/country.dart';
import 'package:travel_explorer/providers/country_provider.dart';
import 'package:travel_explorer/services/country_service.dart';
import 'package:travel_explorer/services/storage_service.dart';

/// Fake service: returns a fixed list, no network.
class FakeCountryService extends CountryService {
  FakeCountryService(this.countries) : super(apiKey: 'fake');
  final List<Country> countries;

  @override
  Future<List<Country>> fetchAllCountries() async => countries;
}

Country country(String code, String name, String capital, String region, int population) =>
    Country(
      code: code,
      name: name,
      capital: capital,
      region: region,
      population: population,
      flagUrl: '',
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CountryProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({}); // empty fake storage
    provider = CountryProvider(
      service: FakeCountryService([
        country('TN', 'Tunisia', 'Tunis', 'Africa', 12000000),
        country('FR', 'France', 'Paris', 'Europe', 68000000),
        country('JP', 'Japan', 'Tokyo', 'Asia', 124000000),
        country('MT', 'Malta', 'Valletta', 'Europe', 500000),
      ]),
      storage: StorageService(),
    );
    await provider.init();
  });

  test('loads the countries, sorted by name by default', () {
    expect(provider.visibleCountries.map((c) => c.code), ['FR', 'JP', 'MT', 'TN']);
  });

  test('search matches name or capital, case insensitive', () {
    provider.setQuery('TUN');
    expect(provider.visibleCountries.map((c) => c.code), ['TN']);
    provider.setQuery('paris');
    expect(provider.visibleCountries.map((c) => c.code), ['FR']);
  });

  test('region filter + sort by population', () {
    provider.setRegion('Europe');
    provider.setSortOption(SortOption.population);
    expect(provider.visibleCountries.map((c) => c.code), ['FR', 'MT']);
  });

  test('regions list starts with All', () {
    expect(provider.regions, ['All', 'Africa', 'Asia', 'Europe']);
  });

  test('favorites are toggled and saved', () async {
    await provider.toggleFavorite('JP');
    expect(provider.isFavorite('JP'), isTrue);
    expect(provider.favoriteCountries.single.name, 'Japan');

    // A new provider reads them back from shared_preferences.
    final restarted = CountryProvider(
      service: FakeCountryService([]),
      storage: StorageService(),
    );
    await restarted.init();
    expect(restarted.isFavorite('JP'), isTrue);

    await provider.toggleFavorite('JP');
    expect(provider.isFavorite('JP'), isFalse);
  });
}
