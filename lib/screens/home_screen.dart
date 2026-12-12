import 'package:flutter/material.dart';

import 'explore_screen.dart';
import 'my_trips_screen.dart';

/// Bottom navigation between Explore and My Trips.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps both screens alive: the search text and the
      // scroll position of Explore are kept when we switch tab.
      // HeroMode: the flag animation only starts from the visible tab.
      body: IndexedStack(
        index: _index,
        children: [
          HeroMode(enabled: _index == 0, child: const ExploreScreen()),
          const MyTripsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.public_outlined),
            selectedIcon: Icon(Icons.public),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.luggage_outlined),
            selectedIcon: Icon(Icons.luggage),
            label: 'My Trips',
          ),
        ],
      ),
    );
  }
}
