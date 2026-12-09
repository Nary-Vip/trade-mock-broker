import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../market/quote.dart';
import '../market/stock_catalog.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'change_text.dart';
import 'price_text.dart';
import 'price_tick_indicator.dart';

class QuoteRow extends StatelessWidget {
  const QuoteRow({
    required this.symbol,
    required this.quote,
    this.onTap,
    this.trailing,
    super.key,
  });

  final String symbol;
  final ValueListenable<Quote> quote;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.divider)),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.large,
              vertical: AppSpacing.small,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(symbol, style: text.titleMedium),
                      Text(
                        StockCatalog.exchange,
                        style: text.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _LivePrice(quote),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LivePrice extends StatelessWidget {
  const _LivePrice(this.quote);

  final ValueListenable<Quote> quote;

  Widget _priceCell(Quote current) => Padding(
    padding: const EdgeInsets.all(AppSpacing.small),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PriceTickIndicator(seq: current.seq, direction: current.direction),
            const SizedBox(width: AppSpacing.small),
            Flexible(child: PriceText(current.ltp)),
          ],
        ),
        ChangeText(change: current.change, basisPoints: current.changePct),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (!TickerMode.valuesOf(context).enabled) return _priceCell(quote.value);

    return ValueListenableBuilder<Quote>(
      valueListenable: quote,
      builder: (context, current, child) => _priceCell(current),
    );
  }
}
