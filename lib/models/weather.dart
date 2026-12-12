/// Current weather from Open-Meteo (`current_weather=true`).
class Weather {
  final double temperature; // °C
  final double windSpeed; // km/h
  final int weatherCode; // WMO code
  final bool isDay;

  const Weather({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.isDay,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'] as Map<String, dynamic>;
    return Weather(
      temperature: (current['temperature'] as num).toDouble(),
      windSpeed: (current['windspeed'] as num?)?.toDouble() ?? 0,
      weatherCode: (current['weathercode'] as num?)?.toInt() ?? -1,
      isDay: current['is_day'] == 1,
    );
  }

  /// Text for the WMO weather code.
  String get description => switch (weatherCode) {
        0 => 'Clear sky',
        1 || 2 => 'Partly cloudy',
        3 => 'Overcast',
        45 || 48 => 'Fog',
        >= 51 && <= 57 => 'Drizzle',
        >= 61 && <= 67 => 'Rain',
        >= 71 && <= 77 => 'Snow',
        >= 80 && <= 82 => 'Rain showers',
        85 || 86 => 'Snow showers',
        >= 95 && <= 99 => 'Thunderstorm',
        _ => 'Unknown',
      };

  String get emoji => switch (weatherCode) {
        0 => isDay ? '☀️' : '🌙',
        1 || 2 => '⛅',
        3 => '☁️',
        45 || 48 => '🌫️',
        >= 51 && <= 67 => '🌧️',
        >= 71 && <= 77 => '❄️',
        >= 80 && <= 82 => '🌦️',
        85 || 86 => '🌨️',
        >= 95 && <= 99 => '⛈️',
        _ => '🌡️',
      };
}
