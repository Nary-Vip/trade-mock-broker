import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/market/quote.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_motion.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../domain/order.dart';
import '../../../domain/order_failure.dart';
import '../ticket_bloc.dart';

class TicketFooter extends StatelessWidget {
  const TicketFooter({required this.quote, super.key});

  final ValueListenable<Quote> quote;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        TicketBloc,
        TicketState,
        (OrderSide, int?, TicketAccount?, TicketStatus)
      >(
        selector: (state) =>
            (state.side, state.quantity, state.account, state.status),
        builder: (context, fields) {
          final (side, quantity, account, status) = fields;
          if (account == null) return const SizedBox.shrink();

          return SafeArea(
            top: false,
            minimum: const EdgeInsets.all(AppSpacing.large),
            child: _SubmitButton(
              quote: quote,
              side: side,
              account: account,
              quantity: quantity,
              status: status,
            ),
          );
        },
      );
}

class _SubmitButton extends StatefulWidget {
  const _SubmitButton({
    required this.quote,
    required this.side,
    required this.account,
    required this.quantity,
    required this.status,
  });

  final ValueListenable<Quote> quote;
  final OrderSide side;
  final TicketAccount account;
  final int? quantity;
  final TicketStatus status;

  @override
  State<_SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<_SubmitButton> {
  late bool _enabled;

  bool get _canSubmit {
    final qty = widget.quantity;
    if (qty == null || widget.status != TicketStatus.ready) return false;
    return orderLimitFailure(
          side: widget.side,
          quantity: qty,
          value: widget.quote.value.ltp * qty,
          account: widget.account,
        ) ==
        null;
  }

  @override
  void initState() {
    super.initState();
    _enabled = _canSubmit;
    widget.quote.addListener(_updateEligibility);
  }

  @override
  void didUpdateWidget(_SubmitButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quote != widget.quote) {
      oldWidget.quote.removeListener(_updateEligibility);
      widget.quote.addListener(_updateEligibility);
    }
    _enabled = _canSubmit;
  }

  void _updateEligibility() {
    final enabled = _canSubmit;
    if (enabled != _enabled) setState(() => _enabled = enabled);
  }

  @override
  void dispose() {
    widget.quote.removeListener(_updateEligibility);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final accent = widget.side == OrderSide.buy
        ? AppColors.buy
        : AppColors.sell;
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: accent),
      duration: reduceMotion ? Duration.zero : AppDurations.fast,
      curve: AppCurves.standard,
      builder: (context, color, child) => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: reduceMotion ? accent : color,
          foregroundColor: AppColors.background,
        ),
        onPressed: !_enabled
            ? null
            : () {
                FocusScope.of(context).unfocus();
                context.read<TicketBloc>().add(const TicketSubmitted());
              },
        child: child,
      ),
      child: widget.status == TicketStatus.submitting
          ? const SizedBox.square(
              dimension: AppSizes.buttonSpinnerDiameter,
              child: CircularProgressIndicator(
                strokeWidth: AppSizes.buttonSpinnerStrokeWidth,
                semanticsLabel: 'Placing order',
              ),
            )
          : Text('Place ${widget.side.label} order'),
    );
  }
}
