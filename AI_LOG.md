# AI_LOG

How I used AI (Claude) on this project, what was wrong, and what I checked or fixed myself.

## Entry 1: First version of the project

**What I asked**
I gave Claude the project brief (PDF) and asked for the full app following the requirements table, plus an explanation of the code for the defense.

**What the AI produced**
The folder structure (models, services, providers, screens, widgets), the models, services, providers, screens and widgets, the "Trip budget" twist, unit tests and the README.

**What was wrong / missing, and what I did**
- The AI could not compile the code in its environment. So I ran and tested everything myself.
- `flutter create .` failed to build plugins: Windows needs Developer Mode for plugins like `shared_preferences`. I enabled it in the Windows settings.
- `flutter analyze` found 1 info: `List<String>` inside a doc comment was read as HTML (`unintended_html_in_doc_comment`, `storage_service.dart` line 10). I wrapped it in backticks. Result: "No issues found!".
- `flutter test`: all 23 tests passed.
- I tested my API key with `curl` before running the app.
- On Chrome, the key needs allowed origins. I ran the app as a Windows desktop app instead, which has no browser restriction.

## Entry 2: REST Countries v5, not v3.1

**What I asked**
How to load all the countries.

**The problem**
Many tutorials and AI answers still use `restcountries.com/v3.1/all`, which is shut down. The v5 format is different: countries are in `data.objects`, pagination is in `data.meta.more`, and field names changed (`names.common`, `codes.alpha_2`, `capitals[0].name`).

**What I checked**
- I called the API with `curl` and my key. The answer had `data.objects` and `meta` with `"more": false`.
- In the app, 254 countries load: 3 requests of 100 (offset 0, 100, 200), stopping when `meta.more` is false.
- If the answer has no `data.objects`, the app shows an error instead of crashing (test "v3.1-style answer" in `services_test.dart`).

## Entry 3: Second APIs chained from the first one

**What I checked**
- Japan: coordinates 36.00, 138.00 from REST Countries are sent to Open-Meteo. The app showed 2.4 °C, partly cloudy, wind 6 km/h.
- The currency `JPY` from REST Countries is sent to Frankfurter. The app showed 1 USD = 161.20 JPY.
- Tunisia: Frankfurter does not support TND. The app shows "TND is not supported by Frankfurter" and does not crash. No Retry button, because retrying would fail again.

## Entry 4: Requests started after the first frame

**Point I understood**
The weather and currency requests start in `addPostFrameCallback`, not directly in `initState` and never in `build`. In `initState`, the provider would call `notifyListeners()` while Flutter is still building the screen, which throws "setState() or markNeedsBuild() called during build". In `build`, every rebuild would send a new request and use the 1,000 requests/month quota.

## Entry 5: Personal twist "Trip budget" and the number of days

**What I checked**
- A trip from 13/12/2026 to 02/01/2027 shows 21 days. I counted by hand: 19 days in December (13 to 31) + 2 in January = 21.
- 100 EUR/day × 21 days = 2,100 EUR ≈ 366,282 JPY, shown on the trip card.
- A trip with no budget shows "No budget set".
- The number of days compares UTC dates, so a daylight-saving change cannot remove a day (unit test in `models_test.dart`).

## Entry 6: Persistence

**What I checked**
I added a favorite and two trips, closed the app and ran it again. The favorite and both trips were still there (`shared_preferences`).
