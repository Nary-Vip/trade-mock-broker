import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_motion.dart';
import '../../../domain/order.dart';
import '../ticket_bloc.dart';

class TicketSideToggle extends StatelessWidget {
  const TicketSideToggle({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<TicketBloc, TicketState, (OrderSide, bool)>(
        selector: (state) => (state.side, state.locked),
        builder: (context, selection) {
          final (side, locked) = selection;
          return SegmentedButton<OrderSide>(
            segments: [
              for (final option in OrderSide.values)
                ButtonSegment(value: option, label: Text(option.label)),
            ],
            selected: {side},
            onSelectionChanged: locked
                ? null
                : (sides) => context.read<TicketBloc>().add(
                    TicketSideChanged(sides.single),
                  ),
            style: ButtonStyle(
              animationDuration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppDurations.fast,
              backgroundColor: WidgetStateProperty.fromMap({
                WidgetState.selected: side == OrderSide.buy
                    ? AppColors.buy
                    : AppColors.sell,
              }),
              foregroundColor: const WidgetStateProperty.fromMap({
                WidgetState.selected: AppColors.background,
              }),
            ),
          );
        },
      );
}

class TicketQuantityField extends StatelessWidget {
  const TicketQuantityField({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<TicketBloc, TicketState, (String?, bool)>(
        selector: (state) => (state.quantityError, state.locked),
        builder: (context, input) {
          final (error, locked) = input;
          return TextFormField(
            initialValue: context.read<TicketBloc>().state.quantityText,
            readOnly: locked,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: 'Quantity',
              errorText: error,
            ),
            onChanged: (text) =>
                context.read<TicketBloc>().add(TicketQuantityChanged(text)),
          );
        },
      );
}
