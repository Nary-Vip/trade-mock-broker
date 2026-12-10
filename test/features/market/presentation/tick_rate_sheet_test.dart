import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/core/market/mock_market_feed.dart';
import 'package:trading_app/features/market/presentation/tick_rate_sheet.dart';

void main() {
  testWidgets('reports a steady rate that never mixes two presets', (
    tester,
  ) async {
    final feed = MockMarketFeed()..start();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TickRateSheet(feed: feed)),
      ),
    );
    expect(_meter(tester), 'Measuring delivered updates…');

    for (final rate in [10, 1, 5, 2]) {
      await tester.pump(const Duration(milliseconds: 430));
      await tester.tap(find.text('$rate'));
      await tester.pump();
      expect(_meter(tester), 'Measuring delivered updates…');

      await tester.pump(const Duration(milliseconds: 1300));
      for (var second = 0; second < 4; second++) {
        await tester.pump(const Duration(seconds: 1));
        expect(
          _meter(tester),
          '${rate * 10} delivered updates/sec across all stocks',
        );
      }
    }

    await tester.pumpWidget(const SizedBox());
    feed.dispose();
  });
}

String _meter(WidgetTester tester) =>
    tester.widget<Text>(find.textContaining('delivered updates')).data!;
