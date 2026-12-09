import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/app/router.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/market/mock_market_feed.dart';
import 'package:trading_app/features/holdings/data/holdings_repository.dart';
import 'package:trading_app/features/watchlist/data/watchlist_repository.dart';
import 'package:trading_app/features/watchlist/domain/watchlist.dart';

class _MockWatchlistRepository extends Mock implements WatchlistRepository {}

class _MockHoldingsRepository extends Mock implements HoldingsRepository {}

void main() {
  testWidgets('opens dark and keeps a tab branch mounted across switches', (
    tester,
  ) async {
    final router = createRouter();
    final feed = MockMarketFeed();
    final watchlistsRepo = _MockWatchlistRepository();
    final holdingsRepo = _MockHoldingsRepository();
    when(holdingsRepo.watch).thenAnswer((_) => Stream.value([]));
    when(watchlistsRepo.watchAll).thenAnswer(
      (_) => Stream.value([
        const Watchlist(id: 1, name: 'My Watchlist', symbols: []),
      ]),
    );
    addTearDown(router.dispose);
    addTearDown(feed.dispose);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<MarketFeed>.value(value: feed),
          RepositoryProvider<WatchlistRepository>.value(value: watchlistsRepo),
          RepositoryProvider<HoldingsRepository>.value(value: holdingsRepo),
        ],
        child: TradingApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    final watchlists = find.text('This watchlist is empty.');
    final watchlistsElement = tester.element(watchlists);
    expect(Theme.of(watchlistsElement).brightness, Brightness.dark);

    await tester.tap(find.text('Market'));
    await tester.pumpAndSettle();
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('₹2,950.00'), findsOneWidget);

    await tester.tap(find.byTooltip('Tick rate'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '10'));
    expect(feed.ticksPerSecond, 10);
    Navigator.of(tester.element(find.text('Ticks per second per stock'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Holdings'));
    await tester.pumpAndSettle();
    expect(find.text('You have no holdings yet.'), findsOneWidget);

    await tester.tap(find.text('Watchlists'));
    await tester.pumpAndSettle();
    expect(tester.element(watchlists), same(watchlistsElement));
  });
}
