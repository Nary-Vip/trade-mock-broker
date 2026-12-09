import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart' hide Order;
import '../../../core/market/market_feed.dart';
import '../../../core/money/money.dart';
import '../domain/order.dart';
import '../domain/order_failure.dart';

class TradingRepository {
  TradingRepository(this._db, this._feed);

  final AppDatabase _db;
  final MarketFeed _feed;

  Stream<TicketAccount> watchAccount(String symbol) {
    final wallet = _db.wallet;
    final holdings = _db.holdings;
    final query = _db.select(wallet).join([
      leftOuterJoin(holdings, holdings.symbol.equals(symbol)),
    ])..where(wallet.id.equals(AppDatabase.walletId));

    return query
        .watchSingle()
        .map(
          (row) => (
            balance: Money(row.readTable(wallet).balancePaise),
            heldQuantity: row.readTableOrNull(holdings)?.qty ?? 0,
          ),
        )
        .distinct();
  }

  Future<Order> placeMarketOrder(
    String symbol,
    OrderSide side,
    int quantity,
  ) async {
    if (quantity < 1 || quantity > maxOrderQty) {
      throw const OrderFailure.invalidQuantity();
    }
    final price = _feed.snapshot(symbol).ltp;
    final value = price * quantity;

    return _db.transaction(() async {
      final walletQuery = _db.select(_db.wallet)
        ..where((row) => row.id.equals(AppDatabase.walletId));
      final wallet = await walletQuery.getSingle();
      final holdingsQuery = _db.select(_db.holdings)
        ..where((row) => row.symbol.equals(symbol));
      final holding = await holdingsQuery.getSingleOrNull();
      final balance = Money(wallet.balancePaise);
      final held = holding?.qty ?? 0;
      final costPaise = holding?.totalCostPaise ?? 0;
      final failure = orderLimitFailure(
        side: side,
        quantity: quantity,
        value: value,
        account: (balance: balance, heldQuantity: held),
      );
      if (failure != null) throw failure;

      final Money newBalance;
      final int newQuantity;
      final int newCostPaise;
      switch (side) {
        case OrderSide.buy:
          newBalance = balance - value;
          newQuantity = held + quantity;
          newCostPaise = costPaise + value.paise;
        case OrderSide.sell:
          newBalance = balance + value;
          newQuantity = held - quantity;
          newCostPaise = _remainingCost(costPaise, newQuantity, held);
      }

      await (_db.update(_db.wallet)
            ..where((row) => row.id.equals(AppDatabase.walletId)))
          .write(WalletCompanion(balancePaise: Value(newBalance.paise)));

      if (newQuantity == 0) {
        await (_db.delete(
          _db.holdings,
        )..where((row) => row.symbol.equals(symbol))).go();
      } else {
        await _db
            .into(_db.holdings)
            .insertOnConflictUpdate(
              HoldingsCompanion.insert(
                symbol: symbol,
                qty: newQuantity,
                totalCostPaise: newCostPaise,
              ),
            );
      }

      final createdAt = DateTime.now().toUtc();
      final id = await _db
          .into(_db.orders)
          .insert(
            OrdersCompanion.insert(
              symbol: symbol,
              side: side.name,
              qty: quantity,
              pricePaise: price.paise,
              valuePaise: value.paise,
              createdAt: createdAt,
            ),
          );
      return Order(
        id: id,
        symbol: symbol,
        side: side,
        quantity: quantity,
        price: price,
        value: value,
        createdAt: createdAt,
      );
    });
  }

  int _remainingCost(int costPaise, int remaining, int held) {
    if (remaining == 0) return 0;
    // Use a wide intermediate for proportional cost before rounding to paise.
    final divisor = BigInt.from(held);
    final numerator = BigInt.from(costPaise) * BigInt.from(remaining);
    return ((numerator + BigInt.from(held ~/ 2)) ~/ divisor).toInt();
  }
}
