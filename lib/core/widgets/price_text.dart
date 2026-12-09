import 'package:material_ui/material_ui.dart';

import '../money/money.dart';
import '../money/money_formatter.dart';
import '../theme/app_typography.dart';

class PriceText extends StatelessWidget {
  const PriceText(this.price, {super.key});

  final Money price;

  @override
  Widget build(BuildContext context) => Text(
    MoneyFormatter.format(price),
    textAlign: TextAlign.end,
    style: Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontFeatures: AppTypography.tabularFigures),
  );
}
