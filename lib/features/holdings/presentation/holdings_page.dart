import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/market/market_feed.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../data/holdings_repository.dart';
import '../domain/holdings_sort.dart';
import 'cubit/holdings_cubit.dart';
import 'widgets/holdings_list.dart';
import 'widgets/summary_header.dart';

class HoldingsPage extends StatelessWidget {
  const HoldingsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => HoldingsCubit(
      context.read<HoldingsRepository>(),
      context.read<MarketFeed>(),
    )..load(),
    child: const HoldingsView(),
  );
}

class HoldingsView extends StatefulWidget {
  const HoldingsView({super.key});

  @override
  State<HoldingsView> createState() => _HoldingsViewState();
}

class _HoldingsViewState extends State<HoldingsView>
    with SingleTickerProviderStateMixin {
  static const _initialSortOpacity = 0.75;

  late final _sortFade = AnimationController(
    vsync: this,
    value: 1,
    duration: AppDurations.fast,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.read<HoldingsCubit>().setVisible(
      TickerMode.valuesOf(context).enabled,
    );
    if (MediaQuery.disableAnimationsOf(context)) _sortFade.value = 1;
  }

  @override
  void dispose() {
    _sortFade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const SectionHeader('Holdings'),
      actions: [
        BlocSelector<HoldingsCubit, HoldingsState, (HoldingsSort, bool)>(
          selector: (state) => (state.sort, state.positions.isNotEmpty),
          builder: (context, selection) {
            final (sort, hasPositions) = selection;
            return PopupMenuButton<HoldingsSort>(
              icon: const Icon(Icons.sort),
              tooltip: 'Sort holdings',
              enabled: hasPositions,
              onSelected: context.read<HoldingsCubit>().setSort,
              itemBuilder: (context) => [
                for (final option in HoldingsSort.values)
                  CheckedPopupMenuItem(
                    value: option,
                    checked: option == sort,
                    child: Text(option.label),
                  ),
              ],
            );
          },
        ),
      ],
    ),
    body: BlocSelector<HoldingsCubit, HoldingsState, (HoldingsStatus, bool)>(
      selector: (state) => (state.status, state.positions.isEmpty),
      builder: (context, display) => switch (display) {
        (HoldingsStatus.loading, _) => const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading holdings'),
        ),
        (HoldingsStatus.failure, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: EmptyState(
            icon: Icons.error_outline,
            message: 'Could not load your holdings.',
            action: AppButton(
              label: 'Try again',
              onPressed: context.read<HoldingsCubit>().load,
            ),
          ),
        ),
        (HoldingsStatus.ready, true) => const Padding(
          padding: EdgeInsets.all(AppSpacing.page),
          child: EmptyState(
            icon: Icons.work_outline,
            message: 'You have no holdings yet.',
          ),
        ),
        (HoldingsStatus.ready, false) => Column(
          children: [
            const SummaryHeader(),
            Expanded(
              child: BlocListener<HoldingsCubit, HoldingsState>(
                listenWhen: (previous, current) =>
                    previous.sort != current.sort,
                listener: (context, _) {
                  if (!MediaQuery.disableAnimationsOf(context)) {
                    _sortFade.forward(from: _initialSortOpacity);
                  }
                },
                child: FadeTransition(
                  opacity: _sortFade,
                  child: const HoldingsList(),
                ),
              ),
            ),
          ],
        ),
      },
    ),
  );
}
