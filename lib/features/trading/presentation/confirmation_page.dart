import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/money/money_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/fade_in.dart';
import '../../../core/widgets/section_header.dart';
import '../domain/order.dart';
import 'order_value_row.dart';

class ConfirmationPage extends StatelessWidget {
  const ConfirmationPage({required this.order, super.key});

  static const _initialCheckScale = 0.85;

  final Order order;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const SectionHeader('Order confirmation')),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: _initialCheckScale, end: 1),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppDurations.medium,
            curve: AppCurves.confirmationOvershoot,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: const Icon(
              Icons.check_circle_outline,
              color: AppColors.gain,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        SectionHeader('${order.side.label} order filled'),
        const SizedBox(height: AppSpacing.page),
        FadeIn(
          delay: AppDurations.medium,
          child: Column(
            spacing: AppSpacing.medium,
            children: [
              OrderValueRow(label: 'Order ID', value: '#${order.id}'),
              OrderValueRow(label: 'Stock', value: order.symbol),
              OrderValueRow(label: 'Quantity', value: '${order.quantity}'),
              OrderValueRow(
                label: 'Fill price',
                value: MoneyFormatter.format(order.price),
              ),
              OrderValueRow(
                label: order.side == OrderSide.buy
                    ? 'Total paid'
                    : 'Total received',
                value: MoneyFormatter.format(order.value),
              ),
            ],
          ),
        ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      minimum: const EdgeInsets.all(AppSpacing.large),
      child: AppButton(
        label: 'Done',
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.watchlist);
          }
        },
      ),
    ),
  );
}
