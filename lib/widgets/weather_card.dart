import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/travel_info_provider.dart';

/// Live weather of the country (second API: Open-Meteo, from lat/lng).
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key, required this.country});

  final Country country;

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  @override
  void initState() {
    super.initState();
    // The request starts AFTER the first frame: calling notifyListeners()
    // while Flutter is still building the screen throws an error.
    // And it is never in build(), so a rebuild does not send a request.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load({bool force = false}) {
    if (!mounted) return;
    context.read<TravelInfoProvider>().loadWeather(widget.country, force: force);
  }

  @override
  Widget build(BuildContext context) {
    final info = context.watch<TravelInfoProvider>();
    final code = widget.country.code;
    final weather = info.weatherFor(code);
    final error = info.weatherErrorFor(code);
    final theme = Theme.of(context);

    Widget content;
    if (info.isWeatherLoading(code) && weather == null) {
      content = const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (error != null) {
      content = Row(
        children: [
          Icon(Icons.cloud_off, color: theme.colorScheme.error),
          const SizedBox(width: 12),
          Expanded(child: Text(error.message)),
          if (error.isRetryUseful)
            TextButton(
              onPressed: () => _load(force: true),
              child: const Text('Retry'),
            ),
        ],
      );
    } else if (weather != null) {
      content = Row(
        children: [
          Text(weather.emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${weather.temperature.toStringAsFixed(1)} °C',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Text(weather.description),
              ],
            ),
          ),
          Column(
            children: [
              const Icon(Icons.air),
              Text('${weather.windSpeed.toStringAsFixed(0)} km/h'),
            ],
          ),
        ],
      );
    } else {
      content = const SizedBox.shrink();
    }

    return _SectionCard(
      title: 'Weather now',
      subtitle: 'Country center · Open-Meteo',
      child: content,
    );
  }
}

/// Card with a title, used by the detail sections.
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.subtitle, required this.child});

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text(subtitle, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
