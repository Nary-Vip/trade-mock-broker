import 'package:freezed_annotation/freezed_annotation.dart';

import '../money/money.dart';

part 'quote.freezed.dart';

enum QuoteDirection { up, down, flat }

@freezed
abstract class Quote with _$Quote {
  const factory Quote({
    required String symbol,
    required Money ltp,
    required Money prevClose,
    required Money change,
    required int changePct,
    required QuoteDirection direction,
    required int seq,
  }) = _Quote;
}
