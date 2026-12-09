import 'package:freezed_annotation/freezed_annotation.dart';

import '../money/money.dart';

part 'stock.freezed.dart';

@freezed
abstract class Stock with _$Stock {
  const factory Stock({
    required String symbol,
    required Money startingPrice,
    required int volatilityTicks,
  }) = _Stock;
}
