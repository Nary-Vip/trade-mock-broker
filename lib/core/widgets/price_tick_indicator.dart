import 'package:material_ui/material_ui.dart';

import '../market/quote.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_sizes.dart';

class PriceTickIndicator extends StatefulWidget {
  const PriceTickIndicator({
    required this.seq,
    required this.direction,
    super.key,
  });

  final int seq;
  final QuoteDirection direction;
  @override
  State<PriceTickIndicator> createState() => _PriceTickIndicatorState();
}

class _PriceTickIndicatorState extends State<PriceTickIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: AppDurations.flash,
    value: 1,
  );
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) _fade.value = 1;
  }

  @override
  void didUpdateWidget(PriceTickIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.seq != oldWidget.seq &&
        widget.direction != QuoteDirection.flat &&
        !_reduceMotion &&
        !_fade.isAnimating) {
      _fade.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppSizes.priceTickDiameter,
    child: AnimatedBuilder(
      animation: _fade,
      builder: (context, child) {
        final color = switch (widget.direction) {
          QuoteDirection.up => AppColors.gain,
          QuoteDirection.down => AppColors.loss,
          QuoteDirection.flat => Colors.transparent,
        };
        final opacity = 1 - AppCurves.standard.transform(_fade.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: color.a * opacity),
            shape: BoxShape.circle,
          ),
        );
      },
    ),
  );
}
