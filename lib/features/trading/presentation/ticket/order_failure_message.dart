import '../../../../core/money/money_formatter.dart';
import '../../domain/order_failure.dart';

String orderFailureMessage(OrderFailure failure) => switch (failure) {
  InvalidOrderQuantity() => 'Enter a quantity from 1 to 9,99,999.',
  InsufficientOrderBalance(:final requiredAmount, :final balance) =>
    'Insufficient balance (need ${MoneyFormatter.format(requiredAmount)}, available ${MoneyFormatter.format(balance)}).',
  InsufficientOrderShares(heldQuantity: 0) => 'No holding to sell.',
  InsufficientOrderShares(heldQuantity: 1) => 'You hold only 1 share.',
  InsufficientOrderShares(:final heldQuantity) =>
    'You hold only $heldQuantity shares.',
};
