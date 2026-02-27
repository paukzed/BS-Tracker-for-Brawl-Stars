import 'package:flutter/material.dart';

import '../theme.dart';
import 'search_screen.dart';
import 'club_screen.dart';
import 'rankings_screen.dart';
import 'brawlers_screen.dart';
import 'events_screen.dart';
import 'maps_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _i = 0;

  // Cache of created screens — built lazily on first visit.
  final _cache = <int, Widget>{};

  static const _builders = [
    SearchScreen.new,
    ClubScreen.new,
    RankingsScreen.new,
    BrawlersScreen.new,
    EventsScreen.new,
    MapsScreen.new,
  ];

  Widget _screenFor(int i) =>
      _cache.putIfAbsent(i, () => _builders[i](key: ValueKey(i)));

  @override
  Widget build(BuildContext c) => Scaffold(
        body: IndexedStack(
          index: _i,
          children: List.generate(_builders.length, (i) {
            // Unvisited tabs render an empty box — no widget, no API calls.
            if (!_cache.containsKey(i) && i != _i) {
              return const SizedBox.shrink();
            }
            return _screenFor(i);
          }),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(height: 2, color: C.white),
            BottomNavigationBar(
              currentIndex: _i,
              onTap: (i) => setState(() => _i = i),
              backgroundColor: C.bg,
              selectedItemColor: C.gold,
              unselectedItemColor: C.white,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_search),
                  label: 'Игрок',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.group),
                  label: 'Клубы',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.leaderboard),
                  label: 'Рейтинг',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.sports_esports),
                  label: 'Бравлеры',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.event),
                  label: 'События',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.map),
                  label: 'Карты',
                ),
              ],
            ),
          ],
        ),
      );
}
