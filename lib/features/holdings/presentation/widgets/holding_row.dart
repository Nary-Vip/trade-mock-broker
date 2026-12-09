import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/market/quote.dart';
import '../../../../core/money/money_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/change_text.dart';
import '../../../../core/widgets/price_text.dart';
import '../../domain/holding.dart';

class HoldingRow extends StatelessWidget {
  const HoldingRow({
    required this.holding,
    required this.quote,
    required this.onTap,
    super.key,
  });

  final Holding holding;
  final ValueListenable<Quote> quote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(holding.symbol, style: text.titleMedium),
        Text(
          '${holding.quantity} × ${MoneyFormatter.format(holding.averageCost)} avg',
          style: text.bodySmall?.copyWith(
            color: AppColors.textSecondary,
            fontFeatures: AppTypography.tabularFigures,
          ),
        ),
      ],
    );

    Widget prices(BuildContext context, Quote latest, Widget? staticLabel) {
      final value = holding.valueAt(latest.ltp);
      final profit = value - holding.costBasis;
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.small,
              children: [
                staticLabel!,
                Text(
                  'LTP ${MoneyFormatter.format(latest.ltp)}',
                  style: text.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontFeatures: AppTypography.tabularFigures,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                PriceText(value),
                ChangeText(
                  change: profit,
                  basisPoints: profitLossBasisPoints(profit, holding.costBasis),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.large,
            vertical: AppSpacing.medium,
          ),
          child: TickerMode.valuesOf(context).enabled
              ? ValueListenableBuilder<Quote>(
                  valueListenable: quote,
                  builder: prices,
                  child: label,
                )
              : prices(context, quote.value, label),
        ),
      ),
    );
  }
}
