import 'package:flutter/cupertino.dart';

import 'announce_list_screen.dart';
import 'profile_screen.dart';

class MainTabScreen extends StatelessWidget {
  const MainTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.speaker_2),
            activeIcon: Icon(CupertinoIcons.speaker_2_fill),
            label: 'Announcements',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person_circle),
            activeIcon: Icon(CupertinoIcons.person_circle_fill),
            label: 'Profile',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        switch (index) {
          case 0:
            return CupertinoTabView(
              builder: (_) => const AnnounceListScreen(),
            );
          case 1:
            return CupertinoTabView(
              builder: (_) => const ProfileScreen(),
            );
          default:
            return CupertinoTabView(
              builder: (_) => const AnnounceListScreen(),
            );
        }
      },
    );
  }
}
