import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/money/money.dart';
import 'order.dart';

part 'order_failure.freezed.dart';

@freezed
sealed class OrderFailure with _$OrderFailure implements Exception {
  const factory OrderFailure.invalidQuantity() = InvalidOrderQuantity;
  const factory OrderFailure.insufficientBalance({
    required Money requiredAmount,
    required Money balance,
  }) = InsufficientOrderBalance;
  const factory OrderFailure.insufficientShares(int heldQuantity) =
      InsufficientOrderShares;
}

OrderFailure? orderLimitFailure({
  required OrderSide side,
  required int quantity,
  required Money value,
  required TicketAccount account,
}) => switch (side) {
  OrderSide.buy when value.compareTo(account.balance) > 0 =>
    OrderFailure.insufficientBalance(
      requiredAmount: value,
      balance: account.balance,
    ),
  OrderSide.sell when quantity > account.heldQuantity =>
    OrderFailure.insufficientShares(account.heldQuantity),
  _ => null,
};
