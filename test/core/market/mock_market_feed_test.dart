import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/market/feed_config.dart';
import 'package:trading_app/core/market/mock_market_feed.dart';
import 'package:trading_app/core/market/quote.dart';
import 'package:trading_app/core/market/stock_catalog.dart';

void main() {
  for (final rate in FeedConfig.presets) {
    test('delivers $rate updates per stock each second', () {
      fakeAsync((time) {
        final feed = MockMarketFeed(random: Random(19));
        addTearDown(feed.dispose);
        final publicationCounts = <String, int>{};

        for (final stock in StockCatalog.all) {
          final listenable = feed.quoteOf(stock.symbol);
          publicationCounts[stock.symbol] = 0;
          var previous = listenable.value;
          listenable.addListener(() {
            final current = listenable.value;
            publicationCounts.update(stock.symbol, (count) => count + 1);
            expect(current.ltp, isNot(previous.ltp));
            expect(current.ltp.paise.remainder(FeedConfig.tickSizePaise), 0);
            expect(
              current.ltp.paise,
              greaterThanOrEqualTo(FeedConfig.tickSizePaise),
            );
            expect(current.prevClose, stock.startingPrice);
            expect(current.change, current.ltp - current.prevClose);
            expect(
              current.direction,
              current.ltp.compareTo(previous.ltp) > 0
                  ? QuoteDirection.up
                  : QuoteDirection.down,
            );
            previous = current;
          });
        }

        feed.setTicksPerSecond(rate);
        feed.start();
        time.elapse(const Duration(seconds: 1));

        expect(publicationCounts.values, everyElement(rate));
        expect(feed.deliveredQuoteCount, rate * StockCatalog.all.length);
      });
    });
  }

  test('publishes one symbol per slot in catalog order', () {
    fakeAsync((time) {
      final feed = MockMarketFeed(random: Random(19));
      addTearDown(feed.dispose);
      final published = <String>[];
      for (final stock in StockCatalog.all) {
        feed
            .quoteOf(stock.symbol)
            .addListener(() => published.add(stock.symbol));
      }
      feed.setTicksPerSecond(10);
      feed.start();

      time.elapse(const Duration(milliseconds: 10));
      expect(published, ['RELIANCE']);

      time.elapse(const Duration(milliseconds: 90));
      expect(published, [for (final stock in StockCatalog.all) stock.symbol]);
    });
  });

  test('coalesces delayed slots into one published batch', () {
    fakeAsync((time) {
      final feed = MockMarketFeed(random: Random(19));
      var batches = 0;
      final subscription = feed.ticks.listen((_) => batches++);
      addTearDown(() async {
        await subscription.cancel();
        feed.dispose();
      });
      feed.setTicksPerSecond(10);
      feed.start();
      time.elapseBlocking(const Duration(milliseconds: 355));
      time.elapse(Duration.zero);

      // 35 missed 10 ms slots: the first five symbols were due four times.
      expect(batches, 1);
      expect(feed.deliveredQuoteCount, StockCatalog.all.length);
      for (final (index, stock) in StockCatalog.all.indexed) {
        expect(feed.snapshot(stock.symbol).seq, index < 5 ? 4 : 3);
      }
    });
  });

  test('changes the rate and stops publishing while paused or disposed', () {
    fakeAsync((time) {
      final feed = MockMarketFeed(random: Random(19));
      feed.setTicksPerSecond(1);
      feed.start();
      time.elapse(const Duration(milliseconds: 150));
      expect(feed.snapshot('TCS').seq, 0);
      time.elapse(const Duration(milliseconds: 50));
      expect(feed.snapshot('TCS').seq, 1);

      feed.setTicksPerSecond(5);
      time.elapse(const Duration(seconds: 1));
      final latest = feed.snapshot('TCS');
      expect(latest.seq, 6);

      feed.pause();
      time.elapse(const Duration(seconds: 1));
      expect(feed.snapshot('TCS'), same(latest));

      feed.start();
      time.elapse(const Duration(milliseconds: 200));
      expect(feed.snapshot('TCS').seq, 7);
      feed.dispose();
      expect(time.pendingTimers, isEmpty);
    });
  });
}
