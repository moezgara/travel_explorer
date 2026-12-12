import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/country_provider.dart';
import '../providers/trip_provider.dart';
import '../widgets/flag_image.dart';
import '../widgets/state_views.dart';
import '../widgets/trip_card.dart';
import 'country_detail_screen.dart';
import 'trip_form_screen.dart';

/// Screen 3: favorites + planned trips.
class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  void _openForm(BuildContext context, {Trip? trip}) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TripFormScreen(trip: trip)),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this trip?'),
        content: Text('${trip.countryName} will be removed from your trips.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    // After an await, the widget may be gone: check `mounted`.
    if (confirmed == true && context.mounted) {
      await context.read<TripProvider>().deleteTrip(trip.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final countryProvider = context.watch<CountryProvider>();
    final favorites = countryProvider.favoriteCountries;
    final trips = context.watch<TripProvider>().trips;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('New trip'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Text('Favorites (${favorites.length})',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (favorites.isEmpty)
            const Text('Tap ♡ on a country to add it here.')
          else
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: favorites.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final country = favorites[index];
                  // No Hero here: Explore is alive in the same route
                  // (IndexedStack), two identical Hero tags would crash.
                  return SizedBox(
                    width: 120,
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      margin: EdgeInsets.zero,
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => CountryDetailScreen(country: country),
                        )),
                        child: Column(
                          children: [
                            Expanded(child: SizedBox(width: double.infinity, child: FlagImage(url: country.flagUrl))),
                            Padding(
                              padding: const EdgeInsets.all(6),
                              child: Text(country.name,
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 24),
          Text('Planned trips (${trips.length})',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (trips.isEmpty)
            const EmptyView(
              icon: Icons.luggage_outlined,
              message: 'No trip yet. Tap "New trip" or open a country.',
            )
          else
            for (final trip in trips)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TripCard(
                  trip: trip,
                  onEdit: () => _openForm(context, trip: trip),
                  onDelete: () => _confirmDelete(context, trip),
                ),
              ),
        ],
      ),
    );
  }
}
