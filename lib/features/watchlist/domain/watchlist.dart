import 'package:freezed_annotation/freezed_annotation.dart';

part 'watchlist.freezed.dart';

@freezed
abstract class Watchlist with _$Watchlist {
  const factory Watchlist({
    required int id,
    required String name,
    required List<String> symbols,
  }) = _Watchlist;
}
