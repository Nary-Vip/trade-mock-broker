import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/core/database/app_database.dart' hide Order;
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/market/quote.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/trading/data/trading_repository.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/trading/domain/order_failure.dart';

class _MockMarketFeed extends Mock implements MarketFeed {}

void main() {
  late _MockMarketFeed feed;
  late Money price;
  const symbol = 'TCS';

  setUp(() {
    feed = _MockMarketFeed();
    price = const Money(100005);
    when(() => feed.snapshot(symbol)).thenAnswer(
      (_) => Quote(
        symbol: symbol,
        ltp: price,
        prevClose: const Money(100005),
        change: price - const Money(100005),
        changePct: 0,
        direction: QuoteDirection.flat,
        seq: 0,
      ),
    );
  });

  test(
    'buys add exact cost, partial sells allocate it, and full sales clear it',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = TradingRepository(db, feed);
      final first = await repository.placeMarketOrder(symbol, OrderSide.buy, 2);
      expect(first.value, const Money(200010));
      price = const Money(100010);
      await repository.placeMarketOrder(symbol, OrderSide.buy, 1);

      final cost = await db.select(db.holdings).getSingle();
      expect(cost.qty, 3);
      expect(cost.totalCostPaise, 300020);
      expect(
        (await repository.watchAccount(symbol).first).balance,
        const Money(99699980),
      );

      price = const Money(100015);
      final sell = await repository.placeMarketOrder(symbol, OrderSide.sell, 1);
      expect(sell.value, const Money(100015));
      final remaining = await db.select(db.holdings).getSingle();
      expect(remaining.qty, 2);
      expect(remaining.totalCostPaise, 200013);
      expect(
        (await repository.watchAccount(symbol).first).balance,
        const Money(99799995),
      );

      await repository.placeMarketOrder(symbol, OrderSide.sell, 2);
      expect(await db.select(db.holdings).get(), isEmpty);
      expect(await repository.watchAccount(symbol).first, (
        balance: const Money(100000025),
        heldQuantity: 0,
      ));
      expect((await db.select(db.orders).get()).length, 4);
    },
  );

  test(
    'allocates exact remaining cost when the scaled cost exceeds int range',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = TradingRepository(db, feed);
      await db.initialize();
      await db
          .into(db.holdings)
          .insert(
            HoldingsCompanion.insert(
              symbol: symbol,
              qty: 1000000,
              totalCostPaise: 10000000000000001,
            ),
          );

      await repository.placeMarketOrder(symbol, OrderSide.sell, 500000);

      final remaining = await db.select(db.holdings).getSingle();
      expect(remaining.qty, 500000);
      expect(remaining.totalCostPaise, 5000000000000001);
    },
  );

  test(
    'rejects invalid quantity, insufficient cash, and an oversell',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = TradingRepository(db, feed);
      await expectLater(
        repository.placeMarketOrder(symbol, OrderSide.buy, 0),
        throwsA(isA<InvalidOrderQuantity>()),
      );
      await expectLater(
        repository.placeMarketOrder(symbol, OrderSide.buy, 1000),
        throwsA(isA<InsufficientOrderBalance>()),
      );

      await repository.placeMarketOrder(symbol, OrderSide.buy, 1);
      await expectLater(
        repository.placeMarketOrder(symbol, OrderSide.sell, 2),
        throwsA(
          isA<InsufficientOrderShares>().having(
            (e) => e.heldQuantity,
            'held shares',
            1,
          ),
        ),
      );
      expect(await repository.watchAccount(symbol).first, (
        balance: const Money(99899995),
        heldQuantity: 1,
      ));
      expect((await db.select(db.orders).get()).length, 1);
    },
  );

  test(
    'captures the submitted price before the database transaction can start',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = TradingRepository(db, feed);
      final entered = Completer<void>();
      final release = Completer<void>();
      await db.initialize();
      await db
          .update(db.wallet)
          .write(const WalletCompanion(balancePaise: Value(200010)));
      final blocker = db.transaction(() async {
        entered.complete();
        await release.future;
      });
      await entered.future;
      final queued = repository.placeMarketOrder(symbol, OrderSide.buy, 2);
      price = const Money(100010);
      release.complete();
      await blocker;

      final order = await queued;
      verify(() => feed.snapshot(symbol)).called(1);
      expect(order.price, const Money(100005));
      expect(order.value, const Money(200010));
      expect((await db.select(db.orders).getSingle()).pricePaise, 100005);
      expect((await db.select(db.holdings).getSingle()).totalCostPaise, 200010);
      expect(
        (await repository.watchAccount(symbol).first).balance,
        const Money(0),
      );
    },
  );

  test(
    'rolls wallet and holdings back if the order record cannot be saved',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = TradingRepository(db, feed);
      await db.customStatement('''
      CREATE TRIGGER reject_order BEFORE INSERT ON orders
      BEGIN SELECT RAISE(ABORT, 'Order storage failed'); END
    ''');

      await expectLater(
        repository.placeMarketOrder(symbol, OrderSide.buy, 1),
        throwsException,
      );
      expect(await db.select(db.orders).get(), isEmpty);
      expect(await db.select(db.holdings).get(), isEmpty);
      expect(await repository.watchAccount(symbol).first, (
        balance: const Money(100000000),
        heldQuantity: 0,
      ));
    },
  );

  test(
    'preserves wallet, holding cost basis, and order history on reopen',
    () async {
      final directory = await Directory.systemTemp.createTemp('trade_reopen_');
      addTearDown(() => directory.delete(recursive: true));
      final file = File.fromUri(directory.uri.resolve('trading.sqlite'));
      final db = AppDatabase(NativeDatabase(file));
      try {
        final repo = TradingRepository(db, feed);
        await repo.placeMarketOrder(symbol, OrderSide.buy, 3);
        price = const Money(105005);
        await repo.placeMarketOrder(symbol, OrderSide.sell, 1);
      } finally {
        await db.close();
      }

      final restored = AppDatabase(NativeDatabase(file));
      addTearDown(restored.close);
      final repo = TradingRepository(restored, feed);
      expect(await repo.watchAccount(symbol).first, (
        balance: const Money(99804990),
        heldQuantity: 2,
      ));
      expect(
        (await restored.select(restored.holdings).getSingle()).totalCostPaise,
        200010,
      );
      final orders = await restored.select(restored.orders).get();
      expect(orders.map((order) => (order.side, order.qty, order.valuePaise)), [
        ('buy', 3, 300015),
        ('sell', 1, 105005),
      ]);
    },
  );
}
