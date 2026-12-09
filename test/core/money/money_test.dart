import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/money/money_formatter.dart';

void main() {
  test('parses rupees as exact paise', () {
    expect(Money.fromRupees('123456.78'), const Money(12345678));
    expect(Money.fromRupees('-0.05'), const Money(-5));
    expect(Money.fromRupees('12.3'), const Money(1230));
    expect(Money.fromRupees('12'), const Money(1200));
  });

  test('rejects fractions of a paisa and invalid amounts', () {
    for (final input in ['1.005', '1e2', '', 'NaN', '100000000000000000000']) {
      expect(() => Money.fromRupees(input), throwsFormatException);
    }
  });

  test('adds, subtracts, multiplies and compares integer amounts', () {
    final price = Money.fromRupees('10.05');
    expect(price * 3 + const Money(1), const Money(3016));
    expect(price - const Money(1006), const Money(-1));
    expect(price.compareTo(const Money(1006)), lessThan(0));
  });

  test('formats Indian grouping and signed paise', () {
    expect(MoneyFormatter.format(const Money(12345678)), '₹1,23,456.78');
    expect(MoneyFormatter.format(const Money(-5)), '−₹0.05');
    expect(MoneyFormatter.format(const Money(5), showPlus: true), '+₹0.05');
    expect(MoneyFormatter.format(const Money(0), showPlus: true), '₹0.00');
  });
}
