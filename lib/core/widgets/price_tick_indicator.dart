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
  late final Animation<double> _opacity = ReverseAnimation(
    CurvedAnimation(parent: _fade, curve: AppCurves.standard),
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
  Widget build(BuildContext context) {
    final color = switch (widget.direction) {
      QuoteDirection.up => AppColors.gain,
      QuoteDirection.down => AppColors.loss,
      QuoteDirection.flat => Colors.transparent,
    };
    // Fading the layer's opacity skips repainting the row on each frame.
    return FadeTransition(
      opacity: _opacity,
      child: SizedBox.square(
        dimension: AppSizes.priceTickDiameter,
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
