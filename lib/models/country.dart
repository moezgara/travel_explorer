/// One country, built from the REST Countries v5 JSON.
///
/// We only request the fields we need with `response_fields=`:
/// names.common, codes.alpha_2, flag.url_png, capitals, region,
/// population, currencies, coordinates, area.kilometers
class Country {
  final String code; // codes.alpha_2, e.g. "TN"
  final String name; // names.common
  final String capital; // capitals[0].name ('' when the country has none)
  final String region; // region, e.g. "Africa"
  final int population;
  final double? area; // area.kilometers
  final double? lat; // coordinates.lat
  final double? lng; // coordinates.lng
  final String flagUrl; // flag.url_png
  final String? currencyCode; // currencies[0].code, e.g. "TND"
  final String? currencyName;
  final String? currencySymbol;

  const Country({
    required this.code,
    required this.name,
    required this.capital,
    required this.region,
    required this.population,
    required this.flagUrl,
    this.area,
    this.lat,
    this.lng,
    this.currencyCode,
    this.currencyName,
    this.currencySymbol,
  });

  bool get hasCoordinates => lat != null && lng != null;

  factory Country.fromJson(Map<String, dynamic> json) {
    final names = _asMap(json['names']);
    final codes = _asMap(json['codes']);
    final flag = _asMap(json['flag']);
    final coordinates = _asMap(json['coordinates']);
    final area = _asMap(json['area']);
    final capital = _primaryCapital(json['capitals']);
    final currency = _firstMap(json['currencies']);

    final code = (codes['alpha_2'] as String? ?? '').toUpperCase();

    return Country(
      code: code,
      name: names['common'] as String? ?? 'Unknown',
      capital: capital?['name'] as String? ?? '',
      region: json['region'] as String? ?? '',
      population: (json['population'] as num?)?.toInt() ?? 0,
      area: (area['kilometers'] as num?)?.toDouble(),
      lat: (coordinates['lat'] as num?)?.toDouble(),
      lng: (coordinates['lng'] as num?)?.toDouble(),
      // If the API gives no flag URL, the flags CDN works without a key.
      flagUrl: flag['url_png'] as String? ??
          'https://flags.restcountries.com/v5/w320/${code.toLowerCase()}.png',
      currencyCode: (currency?['code'] as String?)?.toUpperCase(),
      currencyName: currency?['name'] as String?,
      currencySymbol: currency?['symbol'] as String?,
    );
  }

  /// Same shape as the API, so the offline cache can be read back
  /// with [Country.fromJson].
  Map<String, dynamic> toJson() => {
        'names': {'common': name},
        'codes': {'alpha_2': code},
        'flag': {'url_png': flagUrl},
        'capitals': capital.isEmpty ? [] : [{'name': capital}],
        'region': region,
        'population': population,
        'currencies': currencyCode == null
            ? []
            : [
                {
                  'code': currencyCode,
                  'name': currencyName,
                  'symbol': currencySymbol,
                }
              ],
        'coordinates': {'lat': lat, 'lng': lng},
        'area': {'kilometers': area},
      };

  // Two Country objects are "the same" when they have the same code.
  // Needed for the destination DropdownMenu in the trip form.
  @override
  bool operator ==(Object other) => other is Country && other.code == code;

  @override
  int get hashCode => code.hashCode;

  static Map<String, dynamic> _asMap(dynamic value) =>
      value is Map<String, dynamic> ? value : const <String, dynamic>{};

  static Map<String, dynamic>? _firstMap(dynamic value) {
    if (value is List && value.isNotEmpty && value.first is Map<String, dynamic>) {
      return value.first as Map<String, dynamic>;
    }
    return null;
  }

  /// Some countries have several capitals (South Africa has 3).
  /// We take the one marked `primary`, otherwise the first one.
  static Map<String, dynamic>? _primaryCapital(dynamic value) {
    if (value is! List) return null;
    final capitals = value.whereType<Map<String, dynamic>>().toList();
    if (capitals.isEmpty) return null;
    return capitals.firstWhere(
      (c) => c['primary'] == true,
      orElse: () => capitals.first,
    );
  }
}
