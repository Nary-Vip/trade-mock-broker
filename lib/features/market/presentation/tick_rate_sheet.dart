import 'dart:async';

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/market/feed_config.dart';
import '../../../core/market/market_feed.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/section_header.dart';

class TickRateSheet extends StatefulWidget {
  const TickRateSheet({required this.feed, super.key});

  final MarketFeed feed;

  @override
  State<TickRateSheet> createState() => _TickRateSheetState();
}

class _TickRateSheetState extends State<TickRateSheet> {
  static const _window = Duration(seconds: 1);

  final _watch = clock.stopwatch();
  late final StreamSubscription<void> _ticks;
  int _windowStartCount = 0;
  int? _deliveredPerSecond;

  @override
  void initState() {
    super.initState();
    _ticks = widget.feed.ticks.listen((_) => _measure());
  }

 
  void _measure() {
    final count = widget.feed.deliveredQuoteCount;
    if (!_watch.isRunning) {
      _windowStartCount = count;
      _watch.start();
      return;
    }
    final elapsed = _watch.elapsed;
    if (elapsed < _window) return;
    final rate =
        ((count - _windowStartCount) *
                Duration.microsecondsPerSecond /
                elapsed.inMicroseconds)
            .round();
    _windowStartCount = count;
    _watch.reset();
    if (_deliveredPerSecond != rate) {
      setState(() => _deliveredPerSecond = rate);
    }
  }

  void _selectRate(int rate) {
    if (rate == widget.feed.ticksPerSecond) return;
    _watch
      ..stop()
      ..reset();
    setState(() {
      widget.feed.setTicksPerSecond(rate);
      _deliveredPerSecond = null;
    });
  }

  @override
  void dispose() {
    unawaited(_ticks.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.small,
        AppSpacing.page,
        AppSpacing.page,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Ticks per second per stock'),
          const SizedBox(height: AppSpacing.medium),
          Wrap(
            spacing: AppSpacing.small,
            children: [
              for (final rate in FeedConfig.presets)
                ChoiceChip(
                  label: Text('$rate'),
                  selected: widget.feed.ticksPerSecond == rate,
                  onSelected: (_) => _selectRate(rate),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.large),
          Text(switch (_deliveredPerSecond) {
            null => 'Measuring delivered updates…',
            final rate => '$rate delivered updates/sec across all stocks',
          }),
        ],
      ),
    ),
  );
}
