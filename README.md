# Travel Explorer

Flutter app to explore countries, check live weather and exchange rates, and plan trips with a budget.

Polytech INTL · Licence Informatique 3 (GLSI) · Atelier Flutter · 2026/2027
Student: Moez Gara

## Screenshots

| Explore | Detail | My Trips | Trip form |
|---|---|---|---|
| ![Explore](screenshots/explore.png) | ![Detail](screenshots/detail.png) | ![My Trips](screenshots/my_trips.png) | ![Trip form](screenshots/trip_form.png) |

> Add your own screenshots in a `screenshots/` folder with these names.

## Features

- **Explore**: grid of ~250 countries (flag, name, capital), search as you type (name or capital), region filter, sort by name or population, pull to refresh.
- **Detail**: capital, region, population, area, currency, coordinates, live weather, currency converter, favorite button, "Plan a trip here".
- **My Trips**: favorites + planned trips (destination, dates, notes, budget). Create, edit, delete.
- **Persistence**: favorites, trips, theme and the last country list are saved with `shared_preferences`.
- **Errors**: no internet, timeout, API down, invalid key (401), quota reached (403), too many requests (429), empty result, unsupported currency. Each one shows a message and a Retry button.

## Personal twist: Trip budget

When planning a trip, you enter a **daily budget** in EUR or USD.
The app multiplies it by the number of days and converts the total into the **destination's currency** with Frankfurter.

Example: 80 EUR/day × 10 days in Japan = 800 EUR ≈ 128 400 JPY.

If Frankfurter does not support the local currency (TND, MAD, DZD...), the app says so clearly and shows the budget in EUR/USD only.
The preview updates live in the form, and every trip card in My Trips shows its converted budget.

## Bonus

- Light / dark mode (saved)
- Hero animation of the flag (Explore → Detail)
- Offline cache of the last country list (used for 12 h, and as a fallback when the API fails)
- Unit tests on models, services and the country provider, plus one widget test

## APIs used

| API | Use | Key |
|---|---|---|
| [REST Countries v5](https://restcountries.com) | Country list (3 pages of 100, `response_fields` to limit the payload) | Yes |
| [Open-Meteo](https://open-meteo.com) | Current weather from `coordinates.lat/lng` | No |
| [Frankfurter](https://frankfurter.dev) | Exchange rates from `currencies[0].code` | No |

## How to run

```bash
git clone https://github.com/<your-account>/travel_explorer.git
cd travel_explorer
flutter create .          # generates android/, ios/, web/... (does not touch lib/)
flutter pub get
flutter run --dart-define=RC_API_KEY=your_key
```

- Get a free key on restcountries.com. The key is read with `String.fromEnvironment('RC_API_KEY')` and is **never committed**.
- **Chrome**: add `localhost` to the allowed origins of your key on the API Keys page, then `flutter run -d chrome --dart-define=RC_API_KEY=your_key`.
- **Android release build**: add `<uses-permission android:name="android.permission.INTERNET"/>` in `android/app/src/main/AndroidManifest.xml` (debug builds already have it).
- Without a key, the app shows a clear "No API key" message and sends no request.

Tests:

```bash
flutter test
```

## Project structure

```
lib/
├── main.dart                 providers registered at the top (MultiProvider)
├── models/                   Country, Trip, Weather (+ fromJson / toJson)
├── services/                 all HTTP and storage code
│   ├── api_client.dart       timeout, network errors, status codes, JSON
│   ├── api_config.dart       URLs + API key
│   ├── api_exception.dart    one error type for every API
│   ├── country_service.dart  REST Countries (pagination)
│   ├── weather_service.dart  Open-Meteo
│   ├── currency_service.dart Frankfurter
│   └── storage_service.dart  shared_preferences
├── providers/                CountryProvider, TripProvider, TravelInfoProvider, ThemeProvider
├── screens/                  Home, Explore, CountryDetail, MyTrips, TripForm
├── widgets/                  CountryCard, WeatherCard, CurrencyConverterCard, BudgetSummary...
├── theme/                    light / dark theme
└── utils/                    number and date formatting
test/                         unit + widget tests
```

## AI usage

See [AI_LOG.md](AI_LOG.md).
