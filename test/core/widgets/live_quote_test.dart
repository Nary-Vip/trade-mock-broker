import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/core/market/quote.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme/app_colors.dart';
import 'package:trading_app/core/theme/app_motion.dart';
import 'package:trading_app/core/widgets/price_text.dart';
import 'package:trading_app/core/widgets/price_tick_indicator.dart';
import 'package:trading_app/core/widgets/quote_row.dart';

void main() {
  testWidgets('a quote tick replaces only its price widgets', (tester) async {
    final first = ValueNotifier(_quote('RELIANCE'));
    final second = ValueNotifier(_quote('TCS'));
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              QuoteRow(symbol: 'RELIANCE', quote: first),
              QuoteRow(symbol: 'TCS', quote: second),
            ],
          ),
        ),
      ),
    );

    final initialPrices = tester
        .widgetList<PriceText>(find.byType(PriceText))
        .toList();
    final staticLabel = tester.widget<Text>(find.text('RELIANCE'));
    first.value = first.value.copyWith(
      seq: 1,
      direction: QuoteDirection.up,
      ltp: const Money(1000005),
    );
    await tester.pump();

    final updatedPrices = tester
        .widgetList<PriceText>(find.byType(PriceText))
        .toList();
    expect(updatedPrices.first.price, const Money(1000005));
    expect(updatedPrices.last, same(initialPrices.last));
    expect(tester.widget<Text>(find.text('RELIANCE')), same(staticLabel));
    final prices = find.byType(PriceText);
    expect(
      tester.getTopRight(prices.first).dx,
      tester.getTopRight(prices.last).dx,
    );
  });

  testWidgets('a hidden row resumes with the latest quote', (tester) async {
    final quote = _ObservedQuote(_quote('TCS'));
    final active = ValueNotifier(true);
    addTearDown(quote.dispose);
    addTearDown(active.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: active,
            child: QuoteRow(symbol: 'TCS', quote: quote),
            builder: (context, visible, child) =>
                TickerMode(enabled: visible, child: child!),
          ),
        ),
      ),
    );

    active.value = false;
    await tester.pump();
    expect(quote.isObserved, isFalse);
    quote.value = quote.value.copyWith(seq: 1, ltp: const Money(100010));
    active.value = true;
    await tester.pump();
    expect(
      tester.widget<PriceText>(find.byType(PriceText)).price,
      const Money(100010),
    );
    expect(quote.isObserved, isTrue);
  });

  testWidgets('overlapping ticks change the tint without restarting the fade', (
    tester,
  ) async {
    final quote = ValueNotifier(_quote('TCS'));
    addTearDown(quote.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: quote,
            builder: (context, current, _) => PriceTickIndicator(
              direction: current.direction,
              seq: current.seq,
            ),
          ),
        ),
      ),
    );

    quote.value = quote.value.copyWith(seq: 1, direction: QuoteDirection.up);
    await tester.pump();
    expect(_flashColor(tester), AppColors.gain);

    const tickInterval = Duration(milliseconds: 100);
    await tester.pump(tickInterval);
    final fading = _flashColor(tester);
    quote.value = quote.value.copyWith(seq: 2, direction: QuoteDirection.down);
    await tester.pump();
    expect(
      _flashColor(tester).withValues(alpha: 1),
      AppColors.loss.withValues(alpha: 1),
    );
    expect(_flashColor(tester).a, closeTo(fading.a, 0.001));

    await tester.pump(tickInterval);
    quote.value = quote.value.copyWith(seq: 3, direction: QuoteDirection.up);
    await tester.pump();
    await tester.pump(AppDurations.flash - tickInterval * 2);
    expect(_flashColor(tester).a, 0);
  });
}

class _ObservedQuote extends ValueNotifier<Quote> {
  _ObservedQuote(super.value);

  bool get isObserved => hasListeners;
}

/// The dot's tint as it appears on screen: its color times the fade opacity.
Color _flashColor(WidgetTester tester) {
  Finder inDot(Type type) => find.descendant(
    of: find.byType(PriceTickIndicator),
    matching: find.byType(type),
  );
  final color =
      (tester.widget<DecoratedBox>(inDot(DecoratedBox)).decoration
              as BoxDecoration)
          .color!;
  final opacity = tester
      .widget<FadeTransition>(inDot(FadeTransition))
      .opacity
      .value;
  return color.withValues(alpha: color.a * opacity);
}

Quote _quote(String symbol) => Quote(
  symbol: symbol,
  ltp: const Money(100000),
  prevClose: const Money(100000),
  change: const Money(0),
  changePct: 0,
  direction: QuoteDirection.flat,
  seq: 0,
);
