import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/country_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/travel_info_provider.dart';
import 'providers/trip_provider.dart';
import 'screens/home_screen.dart';
import 'services/country_service.dart';
import 'services/currency_service.dart';
import 'services/storage_service.dart';
import 'services/weather_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();

  runApp(
    // SM-02: every provider is registered here, at the top of the tree,
    // so every screen (Explore, Detail, My Trips) reads the same objects.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(storage)..init()),
        // `create` runs once: the country list is loaded here, not in build().
        ChangeNotifierProvider(
          create: (_) => CountryProvider(
            service: CountryService(),
            storage: storage,
          )..init(),
        ),
        ChangeNotifierProvider(create: (_) => TripProvider(storage)..init()),
        ChangeNotifierProvider(
          create: (_) => TravelInfoProvider(
            weatherService: WeatherService(),
            currencyService: CurrencyService(),
          ),
        ),
      ],
      child: const TravelExplorerApp(),
    ),
  );
}

class TravelExplorerApp extends StatelessWidget {
  const TravelExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // select: rebuild the app only when the theme mode changes.
    final themeMode = context.select<ThemeProvider, ThemeMode>((p) => p.themeMode);
    return MaterialApp(
      title: 'Travel Explorer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const HomeScreen(),
    );
  }
}
