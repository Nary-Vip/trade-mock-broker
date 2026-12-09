import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/app/router.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/market/mock_market_feed.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/widgets/quote_row.dart';
import 'package:trading_app/features/trading/data/trading_repository.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/watchlist/data/watchlist_repository.dart';
import 'package:trading_app/features/watchlist/domain/watchlist.dart';
import 'package:trading_app/features/watchlist/presentation/watchlist_page.dart';

class _MockWatchlistRepository extends Mock implements WatchlistRepository {}

class _MockTradingRepository extends Mock implements TradingRepository {}

void main() {
  setUpAll(() => registerFallbackValue(<String>[]));

  testWidgets(
    'picks a stock, shares live prices between lists, and routes by symbol',
    (tester) async {
      const primary = Watchlist(
        id: 1,
        name: 'Primary',
        symbols: ['TCS', 'INFY'],
      );
      const other = Watchlist(id: 2, name: 'Other', symbols: ['TCS']);
      final changes = StreamController<List<Watchlist>>();
      final repo = _MockWatchlistRepository();
      final trading = _MockTradingRepository();
      final feed = MockMarketFeed();
      final router = createRouter();
      addTearDown(router.dispose);
      addTearDown(feed.dispose);
      addTearDown(() => unawaited(changes.close()));
      when(repo.watchAll).thenAnswer((_) => changes.stream);
      when(() => trading.watchAccount('RELIANCE')).thenAnswer(
        (_) => Stream.value((balance: const Money(100000000), heldQuantity: 0)),
      );
      final pendingOrder = Completer<Order>();
      when(() => trading.placeMarketOrder('RELIANCE', OrderSide.buy, 2))
          .thenAnswer((_) => pendingOrder.future);
      when(() => repo.addStocks(1, {'RELIANCE'})).thenAnswer((_) async {
        changes.add([
          primary.copyWith(symbols: ['TCS', 'INFY', 'RELIANCE']),
          other,
        ]);
      });
      when(() => repo.reorderStocks(1, any())).thenAnswer((call) async {
        final symbols = call.positionalArguments[1] as List<String>;
        changes.add([primary.copyWith(symbols: symbols), other]);
      });
      final pendingRemoval = Completer<void>();
      when(() => repo.removeStock(1, 'TCS')).thenAnswer((_) async {
        await pendingRemoval.future;
        changes.add([
          primary.copyWith(symbols: ['RELIANCE', 'INFY']),
          other,
        ]);
      });

      changes.add([primary, other]);
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<MarketFeed>.value(value: feed),
            RepositoryProvider<WatchlistRepository>.value(value: repo),
            RepositoryProvider<TradingRepository>.value(value: trading),
          ],
          child: TradingApp(router: router),
        ),
      );
      await tester.pumpAndSettle();

      final tcs = find.ancestor(
        of: find.text('TCS'),
        matching: find.byType(QuoteRow),
      );
      final primaryQuote = tester.widget<QuoteRow>(tcs).quote;
      await tester.tap(find.widgetWithText(ChoiceChip, 'Other'));
      await tester.pumpAndSettle();
      expect(tester.widget<QuoteRow>(tcs).quote, same(primaryQuote));
      await tester.tap(find.widgetWithText(ChoiceChip, 'Primary'));
      await tester.pumpAndSettle();

      final addStocks = find.byTooltip('Add stocks');
      expect(
        find.descendant(of: addStocks, matching: find.byIcon(Icons.add)),
        findsOneWidget,
      );
      await tester.tap(addStocks);
      await tester.pumpAndSettle();
      final existing = find.widgetWithText(CheckboxListTile, 'TCS');
      expect(tester.widget<CheckboxListTile>(existing).onChanged, isNull);
      await tester.tap(find.widgetWithText(CheckboxListTile, 'RELIANCE'));
      await tester.pump();
      await tester.tap(find.text('Add selected'));
      await tester.pumpAndSettle();
      expect(find.text('RELIANCE'), findsOneWidget);

      final handle = find.byTooltip('Reorder RELIANCE');
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await tester.pump();
      for (var i = 0; i < 8; i++) {
        await gesture.moveBy(const Offset(0, -24));
        await tester.pump(const Duration(milliseconds: 32));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      verify(() => repo.reorderStocks(1, ['RELIANCE', 'TCS', 'INFY']))
          .called(1);
      expect(
        tester
            .widgetList<QuoteRow>(find.byType(QuoteRow))
            .map((row) => row.symbol),
        ['RELIANCE', 'TCS', 'INFY'],
      );

      await tester.drag(tcs, const Offset(-650, 0));
      await tester.pumpAndSettle();
      expect(find.text('TCS'), findsNothing);
      verify(() => repo.removeStock(1, 'TCS')).called(1);
      changes.add([
        primary.copyWith(symbols: ['RELIANCE', 'TCS', 'INFY']),
        other,
      ]);
      await tester.pumpAndSettle();
      expect(find.text('TCS'), findsNothing);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Other'));
      await tester.pumpAndSettle();
      expect(find.text('TCS'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Primary'));
      await tester.pumpAndSettle();
      expect(find.text('TCS'), findsNothing);
      await tester.drag(find.text('INFY'), const Offset(-650, 0));
      await tester.pumpAndSettle();
      verifyNever(() => repo.removeStock(1, 'INFY'));
      expect(
        find.text('Wait for the current watchlist change to finish.'),
        findsOneWidget,
      );
      pendingRemoval.complete();
      await tester.pumpAndSettle();
      expect(find.text('TCS'), findsNothing);

      await tester.tap(find.text('RELIANCE'));
      await tester.pumpAndSettle();
      expect(find.text('Order ticket'), findsOneWidget);
      expect(find.text('RELIANCE'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '2');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Place Buy order'));
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Order ticket'), findsOneWidget);
      pendingOrder.complete(
        Order(
          id: 1,
          symbol: 'RELIANCE',
          side: OrderSide.buy,
          quantity: 2,
          price: const Money(295000),
          value: const Money(590000),
          createdAt: DateTime.utc(2026, 12, 8),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Buy order filled'), findsOneWidget);
      expect(find.text('₹5,900.00'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('RELIANCE'), findsOneWidget);
      expect(find.text('Order confirmation'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('long saved names stay on a single bounded chip', (tester) async {
    const name =
        'A long watchlist name that would otherwise fill the chip strip';
    final repo = _MockWatchlistRepository();
    when(repo.watchAll).thenAnswer(
      (_) => Stream.value([const Watchlist(id: 1, name: name, symbols: [])]),
    );
    await tester.pumpWidget(
      RepositoryProvider<WatchlistRepository>.value(
        value: repo,
        child: const MaterialApp(home: WatchlistPage()),
      ),
    );
    await tester.pumpAndSettle();

    final label = find.text(name);
    final text = tester.widget<Text>(label);
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(tester.getSize(label).width, lessThan(200));
  });

  testWidgets('creates, renames and deletes a watchlist through its dialogs', (
    tester,
  ) async {
    final repo = _MockWatchlistRepository();
    final changes = StreamController<List<Watchlist>>();
    addTearDown(() => unawaited(changes.close()));
    when(repo.watchAll).thenAnswer((_) => changes.stream);
    const newList = Watchlist(id: 1, name: 'Tech', symbols: []);
    when(() => repo.create('Tech')).thenAnswer((_) async {
      changes.add([newList]);
      return 1;
    });
    when(() => repo.rename(1, 'Core')).thenAnswer((_) async {
      changes.add([newList.copyWith(name: 'Core')]);
    });
    when(() => repo.delete(1)).thenAnswer((_) async {
      changes.add([]);
    });
    changes.add([]);
    await tester.pumpWidget(
      RepositoryProvider<WatchlistRepository>.value(
        value: repo,
        child: const MaterialApp(home: WatchlistPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create watchlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), ' Tech ');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, 'Tech'), findsOneWidget);

    Future<void> openAction(String label) async {
      await tester.tap(find.byTooltip('Manage watchlists'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await openAction('Rename watchlist');
    final field = find.byType(TextField);
    expect(tester.widget<TextField>(field).controller?.text, 'Tech');
    await tester.enterText(field, 'Core');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, 'Core'), findsOneWidget);

    await openAction('Delete watchlist');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => repo.delete(1));
    await openAction('Delete watchlist');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('You have no watchlists yet.'), findsOneWidget);
    verify(() => repo.delete(1)).called(1);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
