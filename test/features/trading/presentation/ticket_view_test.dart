import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/market/mock_market_feed.dart';
import 'package:trading_app/core/market/quote.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/theme/app_motion.dart';
import 'package:trading_app/features/trading/data/trading_repository.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/trading/presentation/ticket/ticket_page.dart';

class _MockFeed extends Mock implements MarketFeed {}

class _MockTradingRepository extends Mock implements TradingRepository {}

void main() {
  testWidgets('submit color transitions only when motion is enabled', (
    tester,
  ) async {
    final repo = _MockTradingRepository();
    final feed = MockMarketFeed();
    addTearDown(feed.dispose);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    when(() => repo.watchAccount('TCS')).thenAnswer(
      (_) => Stream.value((balance: const Money(100000000), heldQuantity: 1)),
    );
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<MarketFeed>.value(value: feed),
          RepositoryProvider<TradingRepository>.value(value: repo),
        ],
        child: const MaterialApp(
          home: TicketPage(symbol: 'TCS', initialSide: OrderSide.buy),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '1');
    await tester.pumpAndSettle();

    Color? colorFor(String side) {
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Place $side order'),
      );
      expect(button.onPressed, isNotNull);
      return button.style?.backgroundColor?.resolve(const {});
    }

    expect(colorFor('Buy'), AppColors.buy);
    await tester.tap(find.text('Sell'));
    await tester.pump();
    await tester.pump(AppDurations.fast ~/ 2);
    expect(colorFor('Sell'), isNot(anyOf(AppColors.buy, AppColors.sell)));
    await tester.pumpAndSettle();
    expect(colorFor('Sell'), AppColors.sell);

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pump();
    await tester.tap(find.text('Buy'));
    await tester.pump();
    expect(colorFor('Buy'), AppColors.buy);
  });

  testWidgets('live quotes update the projected value and order eligibility', (
    tester,
  ) async {
    final feed = _MockFeed();
    final repo = _MockTradingRepository();
    final quote = ValueNotifier(
      const Quote(
        symbol: 'TCS',
        ltp: Money(100005),
        prevClose: Money(100005),
        change: Money(0),
        changePct: 0,
        direction: QuoteDirection.flat,
        seq: 0,
      ),
    );
    addTearDown(quote.dispose);
    when(() => feed.quoteOf('TCS')).thenReturn(quote);
    when(() => repo.watchAccount('TCS')).thenAnswer(
      (_) => Stream.value((balance: const Money(200010), heldQuantity: 1)),
    );
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<MarketFeed>.value(value: feed),
          RepositoryProvider<TradingRepository>.value(value: repo),
        ],
        child: const MaterialApp(
          home: TicketPage(symbol: 'TCS', initialSide: OrderSide.buy),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final buy = find.widgetWithText(FilledButton, 'Place Buy order');
    await tester.enterText(find.byType(TextField), '2');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(buy).onPressed, isNotNull);
    expect(find.text('₹1,000.05'), findsOneWidget);
    expect(find.text('₹2,000.10'), findsNWidgets(2));

    quote.value = quote.value.copyWith(seq: 1, ltp: const Money(100010));
    await tester.pump();
    expect(find.text('₹1,000.10'), findsOneWidget);
    expect(find.text('₹2,000.20'), findsOneWidget);
    expect(find.textContaining('Insufficient balance'), findsOneWidget);
    expect(tester.widget<FilledButton>(buy).onPressed, isNull);

    await tester.tap(find.text('Sell'));
    await tester.pumpAndSettle();
    expect(find.text('Shares held'), findsOneWidget);
    expect(find.text('You hold only 1 share.'), findsOneWidget);
    final sell = find.widgetWithText(FilledButton, 'Place Sell order');
    expect(tester.widget<FilledButton>(sell).onPressed, isNull);
    await tester.enterText(find.byType(TextField), '1');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(sell).onPressed, isNotNull);
  });

  testWidgets(
    'keeps the entered quantity visible and valid after account retry',
    (tester) async {
      final repo = _MockTradingRepository();
      final feed = MockMarketFeed();
      final updates = StreamController<TicketAccount>();
      const account = (balance: Money(100000000), heldQuantity: 0);
      addTearDown(feed.dispose);
      addTearDown(() => unawaited(updates.close()));
      var watches = 0;
      when(() => repo.watchAccount('TCS')).thenAnswer(
        (_) => watches++ == 0 ? updates.stream : Stream.value(account),
      );

      updates.add(account);
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<MarketFeed>.value(value: feed),
            RepositoryProvider<TradingRepository>.value(value: repo),
          ],
          child: const MaterialApp(
            home: TicketPage(symbol: 'TCS', initialSide: OrderSide.buy),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '2');
      await tester.pumpAndSettle();

      updates.addError(StateError('Account connection lost'));
      await tester.pumpAndSettle();
      expect(
        find.text('Could not load your balance or holdings.'),
        findsOneWidget,
      );
      expect(find.text('Place Buy order'), findsNothing);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        '2',
      );
      final buy = find.widgetWithText(FilledButton, 'Place Buy order');
      expect(tester.widget<FilledButton>(buy).onPressed, isNotNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
