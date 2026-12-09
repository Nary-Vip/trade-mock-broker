import 'package:material_ui/material_ui.dart';

import '../money/money.dart';
import '../money/money_formatter.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class ChangeText extends StatelessWidget {
  const ChangeText({
    required this.change,
    required this.basisPoints,
    super.key,
  });

  final Money change;
  final int basisPoints;

  @override
  Widget build(BuildContext context) {
    final color = switch (change.paise) {
      > 0 => AppColors.gain,
      < 0 => AppColors.loss,
      _ => AppColors.textSecondary,
    };
    final sign = basisPoints < 0 ? '−' : (basisPoints > 0 ? '+' : '');
    final magnitude = basisPoints.abs();
    final fraction = (magnitude % 100).toString().padLeft(2, '0');
    final percent = '$sign${magnitude ~/ 100}.$fraction%';
    return Text(
      '${MoneyFormatter.format(change, showPlus: true)} ($percent)',
      textAlign: TextAlign.end,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: color, fontFeatures: AppTypography.tabularFigures),
    );
  }
}
