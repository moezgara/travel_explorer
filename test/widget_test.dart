import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/country.dart';
import 'package:travel_explorer/widgets/country_card.dart';

void main() {
  testWidgets('CountryCard shows name and capital, and calls back', (tester) async {
    var tapped = false;
    var favoriteTapped = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 200,
          height: 220,
          child: CountryCard(
            country: const Country(
              code: 'TN',
              name: 'Tunisia',
              capital: 'Tunis',
              region: 'Africa',
              population: 1,
              flagUrl: '', // empty: no network in tests
            ),
            isFavorite: false,
            onTap: () => tapped = true,
            onFavoriteTap: () => favoriteTapped = true,
          ),
        ),
      ),
    ));

    expect(find.text('Tunisia'), findsOneWidget);
    expect(find.text('Tunis'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border));
    expect(favoriteTapped, isTrue);

    await tester.tap(find.text('Tunisia'));
    expect(tapped, isTrue);
  });
}
