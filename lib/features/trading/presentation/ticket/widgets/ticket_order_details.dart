import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/market/quote.dart';
import '../../../../../core/money/money_formatter.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../domain/order.dart';
import '../../../domain/order_failure.dart';
import '../../order_value_row.dart';
import '../order_failure_message.dart';
import '../ticket_bloc.dart';

class TicketOrderDetails extends StatelessWidget {
  const TicketOrderDetails({required this.quote, super.key});

  final ValueListenable<Quote> quote;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        TicketBloc,
        TicketState,
        (OrderSide, int?, TicketAccount?, String?)
      >(
        selector: (state) =>
            (state.side, state.quantity, state.account, state.submissionError),
        builder: (context, fields) {
          final (side, quantity, account, submissionError) = fields;
          if (account == null) return const SizedBox.shrink();
          return ValueListenableBuilder<Quote>(
            valueListenable: quote,
            child: Column(
              spacing: AppSpacing.medium,
              children: [
                if (side == OrderSide.sell)
                  OrderValueRow(
                    label: 'Shares held',
                    value: '${account.heldQuantity}',
                  ),
                OrderValueRow(
                  label: 'Available balance',
                  value: MoneyFormatter.format(account.balance),
                ),
              ],
            ),
            builder: (context, current, child) {
              final value = quantity == null ? null : current.ltp * quantity;
              final risk = quantity == null || value == null
                  ? null
                  : orderLimitFailure(
                      side: side,
                      quantity: quantity,
                      value: value,
                      account: account,
                    );
              return Column(
                spacing: AppSpacing.medium,
                children: [
                  OrderValueRow(
                    label: 'Live price',
                    value: MoneyFormatter.format(current.ltp),
                  ),
                  OrderValueRow(
                    label: side == OrderSide.buy
                        ? 'Estimated cost'
                        : 'Estimated proceeds',
                    value: value == null ? '—' : MoneyFormatter.format(value),
                  ),
                  child!,
                  if (risk != null || submissionError != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        risk == null
                            ? submissionError!
                            : orderFailureMessage(risk),
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.loss),
                      ),
                    ),
                ],
              );
            },
          );
        },
      );
}
