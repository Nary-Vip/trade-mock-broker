import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/database/app_database.dart' hide Holding;
import 'package:trading_app/core/market/mock_market_feed.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/holdings/data/holdings_repository.dart';
import 'package:trading_app/features/holdings/domain/holding.dart';
import 'package:trading_app/features/trading/data/trading_repository.dart';
import 'package:trading_app/features/trading/domain/order.dart';

void main() {
  test(
    'reflects committed trades, restores cost basis, and removes a full exit',
    () async {
      final folder = await Directory.systemTemp.createTemp('holdings_test_');
      addTearDown(() => folder.delete(recursive: true));
      final file = File.fromUri(folder.uri.resolve('trading.sqlite'));
      final feed = MockMarketFeed();
      addTearDown(feed.dispose);
      final db = AppDatabase(NativeDatabase(file));
      final quotes = StreamIterator(HoldingsRepository(db).watch());
      final trading = TradingRepository(db, feed);
      const remaining = Holding(
        symbol: 'TCS',
        quantity: 1,
        costBasis: Money(410000),
      );

      try {
        expect(await quotes.moveNext(), isTrue);
        expect(quotes.current, isEmpty);
        await trading.placeMarketOrder('TCS', OrderSide.buy, 2);
        expect(await quotes.moveNext(), isTrue);
        expect(quotes.current.single.quantity, 2);
        await trading.placeMarketOrder('TCS', OrderSide.sell, 1);
        expect(await quotes.moveNext(), isTrue);
        expect(quotes.current, [remaining]);
      } finally {
        await quotes.cancel();
        await db.close();
      }

      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final repo = HoldingsRepository(reopened);
      expect(await repo.watch().first, [remaining]);
      await TradingRepository(
        reopened,
        feed,
      ).placeMarketOrder('TCS', OrderSide.sell, 1);
      expect(await repo.watch().first, isEmpty);
    },
  );
}
