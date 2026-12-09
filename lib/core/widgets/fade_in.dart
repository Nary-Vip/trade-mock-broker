import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';

class FadeIn extends StatelessWidget {
  const FadeIn({required this.child, this.delay = Duration.zero, super.key});

  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = delay + AppDurations.medium;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduceMotion ? Duration.zero : duration,
      curve: Interval(
        delay.inMicroseconds / duration.inMicroseconds,
        1,
        curve: AppCurves.standard,
      ),
      builder: (context, opacity, child) =>
          Opacity(opacity: reduceMotion ? 1 : opacity, child: child),
      child: child,
    );
  }
}
