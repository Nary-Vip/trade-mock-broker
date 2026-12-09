import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/money/money.dart';
import '../../../core/money/scaled_ratio.dart';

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
  if (invested.paise == 0) return 0;
  return roundScaledRatio(profitLoss.paise, 10000, invested.paise);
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
