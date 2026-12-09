import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/market/stock_catalog.dart';
import '../core/theme/app_spacing.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/section_header.dart';
import '../features/market/presentation/market_page.dart';
import '../features/trading/domain/order.dart';
import '../features/trading/presentation/confirmation_page.dart';
import '../features/trading/presentation/ticket/ticket_page.dart';
import '../features/watchlist/presentation/watchlist_page.dart';
import 'routes.dart';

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
                  _Tab.watchlists => const WatchlistPage(),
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
    GoRoute(
      path: AppRoutes.ticket,
      name: 'ticket',
      builder: (context, state) {
        final symbol = state.uri.queryParameters['symbol'];
        if (symbol == null || !StockCatalog.contains(symbol)) {
          return const _UnavailableOrderPage(
            title: 'Order ticket',
            message: 'Select a stock from your watchlist.',
          );
        }
        return TicketPage(
          symbol: symbol,
          initialSide: state.uri.queryParameters['side'] == 'sell'
              ? OrderSide.sell
              : OrderSide.buy,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.confirmation,
      name: 'confirmation',
      builder: (context, state) => switch (state.extra) {
        final Order order => ConfirmationPage(order: order),
        _ => const _UnavailableOrderPage(
          title: 'Order confirmation',
          message: 'Order details are unavailable.',
        ),
      },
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

class _UnavailableOrderPage extends StatelessWidget {
  const _UnavailableOrderPage({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: SectionHeader(title)),
    body: Padding(
      padding: const EdgeInsets.all(AppSpacing.page),
      child: EmptyState(icon: Icons.receipt_long_outlined, message: message),
    ),
  );
}
