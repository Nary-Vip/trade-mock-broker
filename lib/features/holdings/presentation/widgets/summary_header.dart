import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/market/market_feed.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/change_text.dart';
import '../../../../core/widgets/price_text.dart';
import '../../domain/holding.dart';
import '../cubit/holdings_cubit.dart';

class SummaryHeader extends StatelessWidget {
  const SummaryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final feed = context.read<MarketFeed>();
    final live = TickerMode.valuesOf(context).enabled;
    return BlocSelector<HoldingsCubit, HoldingsState, Map<String, Holding>>(
      selector: (state) => state.positions,
      builder: (context, positions) {
        Widget summary(BuildContext context, Widget? child) {
          final totals = portfolioTotals(
            positions.values,
            (symbol) => feed.snapshot(symbol).ltp,
          );
          final profit = totals.currentValue - totals.invested;
          return _SummaryValues(
            totals: totals,
            profit: ChangeText(
              change: profit,
              basisPoints: profitLossBasisPoints(profit, totals.invested),
            ),
          );
        }

        if (!live) return summary(context, null);
        return ListenableBuilder(
          listenable: Listenable.merge(positions.keys.map(feed.quoteOf)),
          builder: summary,
        );
      },
    );
  }
}

class _SummaryValues extends StatelessWidget {
  const _SummaryValues({required this.totals, required this.profit});

  final PortfolioTotals totals;
  final ChangeText profit;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: AppColors.textSecondary);
    return ColoredBox(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          spacing: AppSpacing.medium,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total invested', style: labelStyle),
                      PriceText(totals.invested),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Current value', style: labelStyle),
                      PriceText(totals.currentValue),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(child: Text('Total P&L', style: labelStyle)),
                const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: profit,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
