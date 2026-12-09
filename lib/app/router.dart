import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/section_header.dart';
import '../features/market/presentation/market_page.dart';

abstract final class AppRoutes {
  static const watchlist = '/watchlist';
  static const market = '/market';
  static const holdings = '/holdings';
}

enum _Tab {
  watchlists(
    'Watchlists',
    Icons.bookmark_border,
    Icons.bookmark,
    AppRoutes.watchlist,
  ),
  market('Market', Icons.show_chart, Icons.show_chart, AppRoutes.market),
  holdings('Holdings', Icons.work_outline, Icons.work, AppRoutes.holdings);

  const _Tab(this.label, this.icon, this.selectedIcon, this.path);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String path;
}

GoRouter createRouter() => GoRouter(
  initialLocation: AppRoutes.watchlist,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => _AppShell(navigationShell),
      branches: [
        for (final tab in _Tab.values)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: tab.path,
                name: tab.name,
                builder: (context, state) => switch (tab) {
                  _Tab.watchlists => const _PlaceholderPage(
                    _Tab.watchlists,
                    'Your watchlists will appear here.',
                  ),
                  _Tab.market => const MarketPage(),
                  _Tab.holdings => const _PlaceholderPage(
                    _Tab.holdings,
                    'Your holdings will appear here.',
                  ),
                },
              ),
            ],
          ),
      ],
    ),
  ],
);

class _AppShell extends StatelessWidget {
  const _AppShell(this.navigationShell);

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: navigationShell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: navigationShell.goBranch,
      destinations: [
        for (final tab in _Tab.values)
          NavigationDestination(
            icon: Icon(tab.icon),
            selectedIcon: Icon(tab.selectedIcon),
            label: tab.label,
          ),
      ],
    ),
  );
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage(this.tab, this.message);

  final _Tab tab;
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: SectionHeader(tab.label)),
    body: Padding(
      padding: const EdgeInsets.all(AppSpacing.page),
      child: EmptyState(icon: tab.icon, message: message),
    ),
  );
}
