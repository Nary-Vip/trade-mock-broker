import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/money/money.dart';

part 'order.freezed.dart';

enum OrderSide {
  buy('Buy'),
  sell('Sell');

  const OrderSide(this.label);

  final String label;
}

const maxOrderQty = 999999;

typedef TicketAccount = ({Money balance, int heldQuantity});

@freezed
abstract class Order with _$Order {
  const factory Order({
    required int id,
    required String symbol,
    required OrderSide side,
    required int quantity,
    required Money price,
    required Money value,
    required DateTime createdAt,
  }) = _Order;
}
