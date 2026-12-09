import 'package:flutter/foundation.dart';

import 'quote.dart';

abstract interface class MarketFeed {
  ValueListenable<Quote> quoteOf(String symbol);
  Quote snapshot(String symbol);

  Stream<void> get ticks;

  int get ticksPerSecond;
  int get deliveredQuoteCount;
  void setTicksPerSecond(int rate);
  void start();
  void pause();
  void dispose();
}
