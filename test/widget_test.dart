import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/app/router.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/market/mock_market_feed.dart';

void main() {
  testWidgets('opens dark and keeps a tab branch mounted across switches', (
    tester,
  ) async {
    final router = createRouter();
    final feed = MockMarketFeed();
    addTearDown(router.dispose);
    addTearDown(feed.dispose);
    await tester.pumpWidget(
      RepositoryProvider<MarketFeed>.value(
        value: feed,
        child: TradingApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    final watchlists = find.text('Your watchlists will appear here.');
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
    expect(find.text('Your holdings will appear here.'), findsOneWidget);

    await tester.tap(find.text('Watchlists'));
    await tester.pumpAndSettle();
    expect(tester.element(watchlists), same(watchlistsElement));
  });
}
