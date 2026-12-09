import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/market/quote.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/widgets/change_text.dart';
import 'package:trading_app/features/holdings/data/holdings_repository.dart';
import 'package:trading_app/features/holdings/domain/holding.dart';
import 'package:trading_app/features/holdings/domain/holdings_sort.dart';
import 'package:trading_app/features/holdings/presentation/holdings_page.dart';
import 'package:trading_app/features/holdings/presentation/widgets/holding_row.dart';
import 'package:trading_app/features/holdings/presentation/widgets/summary_header.dart';

class _MockHoldingsRepository extends Mock implements HoldingsRepository {}

class _MockFeed extends Mock implements MarketFeed {}

void main() {
  testWidgets(
    'keeps portfolio totals current and preserves row bindings when ranks cross',
    (tester) async {
      final repo = _MockHoldingsRepository();
      final feed = _MockFeed();
      final ticks = StreamController<void>.broadcast();
      addTearDown(() => unawaited(ticks.close()));
      const holdings = [
        Holding(symbol: 'TCS', quantity: 2, costBasis: Money(200000)),
        Holding(symbol: 'INFY', quantity: 1, costBasis: Money(90000)),
      ];
      final quotes = {
        'TCS': ValueNotifier(_quote('TCS', const Money(90000))),
        'INFY': ValueNotifier(_quote('INFY', const Money(92000))),
      };
      for (final entry in quotes.entries) {
        final (symbol, notifier) = (entry.key, entry.value);
        when(() => feed.quoteOf(symbol)).thenReturn(notifier);
        when(() => feed.snapshot(symbol)).thenAnswer((_) => notifier.value);
        addTearDown(notifier.dispose);
      }
      when(repo.watch).thenAnswer((_) => Stream.value(holdings));
      when(() => feed.ticks).thenAnswer((_) => ticks.stream);
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<MarketFeed>.value(value: feed),
            RepositoryProvider<HoldingsRepository>.value(value: repo),
          ],
          child: const MaterialApp(home: HoldingsPage()),
        ),
      );
      await tester.pumpAndSettle();

      final tcs = find.byKey(const ValueKey('TCS'));
      final infy = find.byKey(const ValueKey('INFY'));
      final tcsListener = find.descendant(
        of: tcs,
        matching: find.byType(ValueListenableBuilder<Quote>),
      );
      final original = tester.element(tcsListener);
      final summaryProfit = find.descendant(
        of: find.byType(SummaryHeader),
        matching: find.byType(ChangeText),
      );
      expect(tester.getTopLeft(infy).dy, lessThan(tester.getTopLeft(tcs).dy));
      expect(
        tester.widget<ChangeText>(summaryProfit).change,
        const Money(-18000),
      );

      quotes['TCS']!.value = _quote('TCS', const Money(110000));
      ticks.add(null);
      await tester.pump();
      final latest = tester.widget<ChangeText>(summaryProfit);
      final rowProfit = tester
          .widgetList<ChangeText>(
            find.descendant(
              of: find.byType(HoldingRow),
              matching: find.byType(ChangeText),
            ),
          )
          .fold(const Money(0), (sum, row) => sum + row.change);
      expect(latest.change, const Money(22000));
      expect(latest.change, rowProfit);
      expect(latest.basisPoints, 759);
      expect(tester.getTopLeft(infy).dy, lessThan(tester.getTopLeft(tcs).dy));

      await tester.pump(const Duration(milliseconds: 310));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(tcs).dy, lessThan(tester.getTopLeft(infy).dy));
      expect(tester.element(tcsListener), same(original));
      expect(
        tester
            .widget<ValueListenableBuilder<Quote>>(tcsListener)
            .valueListenable,
        same(quotes['TCS']),
      );

      await tester.tap(find.byTooltip('Sort holdings'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<HoldingsSort>, 'Symbol'),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(infy).dy, lessThan(tester.getTopLeft(tcs).dy));
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

Quote _quote(String symbol, Money price) => Quote(
  symbol: symbol,
  ltp: price,
  prevClose: const Money(100000),
  change: price - const Money(100000),
  changePct: 0,
  direction: QuoteDirection.flat,
  seq: 0,
);
