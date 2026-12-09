import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/money/money.dart';

part 'holding.freezed.dart';

@freezed
abstract class Holding with _$Holding {
  const Holding._();

  const factory Holding({
    required String symbol,
    required int quantity,
    required Money costBasis,
  }) = _Holding;

  Money get averageCost {
    final whole = costBasis.paise ~/ quantity;
    final roundUp =
        costBasis.paise.remainder(quantity) >= quantity - quantity ~/ 2;
    return Money(roundUp ? whole + 1 : whole);
  }

  Money valueAt(Money price) => price * quantity;
}

int profitLossBasisPoints(Money profitLoss, Money invested) {
  if (invested.paise == 0 || profitLoss.paise == 0) return 0;
  // Keep the scaled intermediate exact even when the paise balance is large.
  final divisor = BigInt.from(invested.paise);
  final scaled = BigInt.from(profitLoss.paise).abs() * BigInt.from(10000);
  final magnitude = ((scaled + divisor ~/ BigInt.two) ~/ divisor).toInt();
  return profitLoss.isNegative ? -magnitude : magnitude;
}

typedef PortfolioTotals = ({Money invested, Money currentValue});

PortfolioTotals portfolioTotals(
  Iterable<Holding> holdings,
  Money Function(String symbol) priceFor,
) {
  var invested = const Money(0);
  var currentValue = const Money(0);
  for (final holding in holdings) {
    invested += holding.costBasis;
    currentValue += holding.valueAt(priceFor(holding.symbol));
  }
  return (invested: invested, currentValue: currentValue);
}
