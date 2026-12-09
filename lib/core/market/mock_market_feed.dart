import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../money/money.dart';
import 'feed_config.dart';
import 'market_feed.dart';
import 'quote.dart';
import 'stock.dart';
import 'stock_catalog.dart';

final class MockMarketFeed implements MarketFeed {
  MockMarketFeed({Random? random}) : _random = random ?? Random();

  final Random _random;
  final _ticks = StreamController<void>.broadcast();
  final _quotes = {
    for (final stock in StockCatalog.all)
      stock.symbol: ValueNotifier(
        Quote(
          symbol: stock.symbol,
          ltp: stock.startingPrice,
          prevClose: stock.startingPrice,
          change: const Money(0),
          changePct: 0,
          direction: QuoteDirection.flat,
          seq: 0,
        ),
      ),
  };

  Timer? _timer;
  bool _disposed = false;

  @override
  int get ticksPerSecond => _ticksPerSecond;
  int _ticksPerSecond = FeedConfig.defaultTicksPerSecond;

  @override
  int get deliveredQuoteCount => _deliveredQuoteCount;
  int _deliveredQuoteCount = 0;

  @override
  Stream<void> get ticks => _ticks.stream;

  @override
  ValueListenable<Quote> quoteOf(String symbol) =>
      _quotes[symbol] ??
      (throw ArgumentError.value(symbol, 'symbol', 'Unknown stock'));

  @override
  Quote snapshot(String symbol) => quoteOf(symbol).value;

  @override
  void setTicksPerSecond(int rate) {
    if (!FeedConfig.presets.contains(rate)) {
      throw ArgumentError.value(rate, 'rate', 'Choose a supported tick rate');
    }
    if (rate == _ticksPerSecond || _disposed) return;
    _ticksPerSecond = rate;
    if (_timer != null) {
      pause();
      start();
    }
  }

  @override
  void start() {
    if (_timer != null || _disposed) return;
    var lastSlot = 0;
    // Each slot publishes the next symbol in turn, so a frame carries about
    // one quote change instead of all of them.
    final slot = Duration(
      microseconds:
          Duration.microsecondsPerSecond ~/
          (_ticksPerSecond * StockCatalog.all.length),
    );
    _timer = Timer.periodic(slot, (timer) {
      final from = lastSlot;
      lastSlot = timer.tick;
      _publish(from, timer.tick);
    });
  }

  @override
  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  /// Publishes slots `from + 1` to `to`. A late callback coalesces the missed
  /// slots: each symbol publishes once with every step it was due.
  void _publish(int from, int to) {
    final stocks = StockCatalog.all;
    for (var index = 0; index < stocks.length; index++) {
      final steps =
          _slotsUpTo(to, index, stocks.length) -
          _slotsUpTo(from, index, stocks.length);
      if (steps == 0) continue;
      final stock = stocks[index];
      final notifier = _quotes[stock.symbol]!;
      final previous = notifier.value;
      final ltp = _walk(stock, previous.ltp, steps);
      final change = ltp - previous.prevClose;
      final close = previous.prevClose.paise;
      final bps = (change.paise.abs() * 10000 + close ~/ 2) ~/ close;

      _deliveredQuoteCount++;
      notifier.value = Quote(
        symbol: stock.symbol,
        ltp: ltp,
        prevClose: previous.prevClose,
        change: change,
        changePct: change.isNegative ? -bps : bps,
        direction: ltp.compareTo(previous.ltp) > 0
            ? QuoteDirection.up
            : QuoteDirection.down,
        seq: previous.seq + steps,
      );
    }
    _ticks.add(null);
  }

  /// Counts the slots among the first [slots] that belong to symbol [index].
  static int _slotsUpTo(int slots, int index, int symbols) =>
      (slots - index + symbols - 1) ~/ symbols;

  Money _walk(Stock stock, Money previous, int steps) {
    const tickSize = FeedConfig.tickSizePaise;
    final start = stock.startingPrice.paise ~/ tickSize;
    final floor = max(1, start ~/ 2);
    final ceiling = start + start ~/ 2;
    final original = previous.paise ~/ tickSize;
    var price = original;
    for (var i = 0; i < steps; i++) {
      final magnitude = 1 + _random.nextInt(stock.volatilityTicks);
      final move = _random.nextBool() ? magnitude : -magnitude;
      final next = (price + move).clamp(floor, ceiling);
      price = next == price ? (price - move).clamp(floor, ceiling) : next;
    }
    // A coalesced batch can end at its starting price after opposite moves.
    if (price == original) price += price == ceiling ? -1 : 1;
    return Money(price * tickSize);
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    pause();
    for (final notifier in _quotes.values) {
      notifier.dispose();
    }
    unawaited(_ticks.close());
  }
}
