import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/country_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/formatters.dart';
import '../widgets/country_card.dart';
import '../widgets/filter_bar.dart';
import '../widgets/search_field.dart';
import '../widgets/state_views.dart';
import 'country_detail_screen.dart';

/// Screen 1: grid of countries with search, region filter, sort
/// and pull to refresh.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  void _openDetail(BuildContext context, Country country) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CountryDetailScreen(country: country)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch: this screen rebuilds on every notifyListeners().
    final provider = context.watch<CountryProvider>();
    final countries = provider.visibleCountries;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Explorer'),
        actions: const [_ThemeButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchField(
              initialValue: provider.query,
              onChanged: provider.setQuery,
            ),
          ),
          if (provider.hasCountries)
            FilterBar(
              regions: provider.regions,
              selectedRegion: provider.region,
              onRegionSelected: provider.setRegion,
              sortOption: provider.sortOption,
              onSortSelected: provider.setSortOption,
              resultCount: countries.length,
            ),
          if (provider.showingCachedData) _OfflineBanner(provider: provider),
          Expanded(child: _buildBody(context, provider, countries)),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    CountryProvider provider,
    List<Country> countries,
  ) {
    final error = provider.error;

    // 1. First load: full-screen spinner.
    if (provider.isLoading && !provider.hasCountries) {
      return const LoadingView();
    }
    // 2. Error and nothing to show: message + Retry.
    if (error != null && !provider.hasCountries) {
      return ErrorView(error: error, onRetry: provider.refresh);
    }

    // 3. Data (possibly empty after search). RefreshIndicator = pull to refresh.
    return RefreshIndicator(
      onRefresh: provider.refresh,
      child: countries.isEmpty
          // A scrollable is needed, otherwise pull to refresh does not work.
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 80),
                EmptyView(message: 'No country matches "${provider.query}".'),
              ],
            )
          : GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                childAspectRatio: 0.95,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: countries.length,
              itemBuilder: (context, index) {
                final country = countries[index];
                return CountryCard(
                  country: country,
                  isFavorite: provider.isFavorite(country.code),
                  onTap: () => _openDetail(context, country),
                  onFavoriteTap: () => provider.toggleFavorite(country.code),
                );
              },
            ),
    );
  }
}

/// Shown when the API failed but we display the saved list.
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.provider});

  final CountryProvider provider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final updated = provider.lastUpdated;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Offline data${updated == null ? '' : ' from ${Formatters.date(updated)}'}. '
              '${provider.error?.message ?? ''}',
              style: theme.textTheme.bodySmall,
            ),
          ),
          TextButton(onPressed: provider.refresh, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _ThemeButton extends StatelessWidget {
  const _ThemeButton();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return IconButton(
      tooltip: theme.isDark ? 'Light mode' : 'Dark mode',
      icon: Icon(theme.isDark ? Icons.light_mode : Icons.dark_mode),
      onPressed: theme.toggle,
    );
  }
}
