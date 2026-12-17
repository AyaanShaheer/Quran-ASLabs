import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_localizations.dart';

/// Five-destination bottom navigation shell (Home/Quran/Hadith/Saved/More).
/// Branch order must match the StatefulShellRoute branches in the router.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinations = <_Destination>[
    _Destination(Icons.home_outlined, Icons.home),
    _Destination(Icons.menu_book_outlined, Icons.menu_book),
    _Destination(Icons.library_books_outlined, Icons.library_books),
    _Destination(Icons.bookmark_outline, Icons.bookmark),
    _Destination(Icons.more_horiz, Icons.more_horiz),
  ];

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = <String>[
      l10n.navHome,
      l10n.navQuran,
      l10n.navHadith,
      l10n.navSaved,
      l10n.navMore,
    ];
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTap,
        destinations: [
          for (var i = 0; i < _destinations.length; i++)
            NavigationDestination(
              icon: Icon(_destinations[i].outlined),
              selectedIcon: Icon(_destinations[i].filled),
              label: labels[i],
              tooltip: labels[i],
            ),
        ],
      ),
    );
  }
}

class _Destination {
  const _Destination(this.outlined, this.filled);
  final IconData outlined;
  final IconData filled;
}
