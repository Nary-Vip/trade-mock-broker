import 'package:intl/intl.dart';

import 'money.dart';

abstract final class MoneyFormatter {
  static final _wholeRupees = NumberFormat.decimalPattern('en_IN');

  static String format(Money money, {bool showPlus = false}) {
    final sign = money.isNegative
        ? '−'
        : (showPlus && money.paise > 0 ? '+' : '');
    final whole = _wholeRupees.format((money.paise ~/ 100).abs());
    final fraction = money.paise
        .remainder(100)
        .abs()
        .toString()
        .padLeft(2, '0');
    return '$sign₹$whole.$fraction';
  }
}
