import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/country_provider.dart';
import '../utils/formatters.dart';
import '../widgets/currency_converter_card.dart';
import '../widgets/flag_image.dart';
import '../widgets/info_row.dart';
import '../widgets/weather_card.dart';
import 'trip_form_screen.dart';

/// Screen 2: country info + weather + currency converter.
class CountryDetailScreen extends StatelessWidget {
  const CountryDetailScreen({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    // select: rebuild only when THIS country's favorite state changes.
    final isFavorite = context.select<CountryProvider, bool>(
      (p) => p.isFavorite(country.code),
    );
    final currency = country.currencyCode == null
        ? 'Unknown'
        : '${country.currencyName ?? country.currencyCode} (${country.currencyCode}'
            '${country.currencySymbol == null ? '' : ' ${country.currencySymbol}'})';

    return Scaffold(
      appBar: AppBar(
        // The back arrow is added automatically by Navigator (NV-01).
        title: Text(country.name),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.redAccent : null,
            ),
            // SM-03: the provider notifies Explore and My Trips at once.
            onPressed: () =>
                context.read<CountryProvider>().toggleFavorite(country.code),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 3 / 2,
              child: Hero(
                tag: 'flag-${country.code}',
                child: FlagImage(url: country.flagUrl),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  InfoRow(
                    icon: Icons.location_city,
                    label: 'Capital',
                    value: country.capital.isEmpty ? '-' : country.capital,
                  ),
                  InfoRow(
                    icon: Icons.public,
                    label: 'Region',
                    value: country.region.isEmpty ? '-' : country.region,
                  ),
                  InfoRow(
                    icon: Icons.people_outline,
                    label: 'Population',
                    value: Formatters.thousands(country.population),
                  ),
                  InfoRow(
                    icon: Icons.square_foot,
                    label: 'Area',
                    value: country.area == null
                        ? '-'
                        : '${Formatters.thousands(country.area!)} km²',
                  ),
                  InfoRow(icon: Icons.payments_outlined, label: 'Currency', value: currency),
                  InfoRow(
                    icon: Icons.my_location,
                    label: 'Coordinates',
                    value: country.hasCoordinates
                        ? '${country.lat!.toStringAsFixed(2)}, ${country.lng!.toStringAsFixed(2)}'
                        : '-',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          WeatherCard(country: country),
          const SizedBox(height: 8),
          CurrencyConverterCard(country: country),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TripFormScreen(initialCountry: country),
              ),
            ),
            icon: const Icon(Icons.flight_takeoff),
            label: const Text('Plan a trip here'),
          ),
        ],
      ),
    );
  }
}
