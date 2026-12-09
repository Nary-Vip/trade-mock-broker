import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/holdings/domain/holding.dart';

void main() {
  test('rounds P&L ties away from zero in both integer paths', () {
    for (final (profit, invested, expected) in const [
      (1, 32, 313),
      (10000000000000000, 64000000000000000, 1563),
    ]) {
      expect(profitLossBasisPoints(Money(profit), Money(invested)), expected);
      expect(profitLossBasisPoints(Money(-profit), Money(invested)), -expected);
    }
  });

  test('rounds a half paisa only for the displayed average', () {
    const holding = Holding(
      symbol: 'TCS',
      quantity: 2,
      costBasis: Money(200011),
    );
    expect(holding.averageCost, const Money(100006));
    const price = Money(100005);
    expect(holding.valueAt(price) - holding.costBasis, const Money(-1));
  });

  test(
    'total P&L sums positions and uses total invested for its percentage',
    () {
      const holdings = [
        Holding(symbol: 'TCS', quantity: 2, costBasis: Money(200000)),
        Holding(symbol: 'INFY', quantity: 1, costBasis: Money(90000)),
      ];
      const prices = {'TCS': Money(110000), 'INFY': Money(86000)};
      final total = portfolioTotals(holdings, (symbol) => prices[symbol]!);

      expect(total.invested, const Money(290000));
      expect(total.currentValue, const Money(306000));
      final profit = total.currentValue - total.invested;
      expect(profit, const Money(16000));
      expect(profitLossBasisPoints(profit, total.invested), 552);
      expect(
        profitLossBasisPoints(const Money(-125), const Money(10000)),
        -125,
      );
      expect(profitLossBasisPoints(const Money(2), const Money(0)), 0);
    },
  );
}
