import 'dart:async';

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
  final _watch = Stopwatch();
  late final Timer _timer;
  late int _lastCount;
  int _deliveredPerSecond = 0;

  @override
  void initState() {
    super.initState();
    _lastCount = widget.feed.deliveredQuoteCount;
    _watch.start();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _sample());
  }

  void _sample() {
    final elapsed = _watch.elapsedMicroseconds;
    if (elapsed == 0) return;
    _watch.reset();
    final count = widget.feed.deliveredQuoteCount;
    final rate =
        ((count - _lastCount) * Duration.microsecondsPerSecond +
            elapsed ~/ 2) ~/
        elapsed;
    _lastCount = count;
    if (_deliveredPerSecond != rate) {
      setState(() => _deliveredPerSecond = rate);
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _watch.stop();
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
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => widget.feed.setTicksPerSecond(rate));
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.large),
          Text('$_deliveredPerSecond delivered updates/sec across all stocks'),
        ],
      ),
    ),
  );
}
