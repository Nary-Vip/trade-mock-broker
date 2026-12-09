import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/market/market_feed.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/quote_row.dart';
import '../../../core/widgets/section_header.dart';
import '../data/watchlist_repository.dart';
import '../domain/watchlist.dart';
import 'cubit/watchlist_cubit.dart';
import 'stock_picker_sheet.dart';

class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        WatchlistCubit(context.read<WatchlistRepository>())..load(),
    child: const WatchlistView(),
  );
}

class WatchlistView extends StatelessWidget {
  const WatchlistView({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocListener<WatchlistCubit, WatchlistState>(
        listenWhen: (previous, current) =>
            current.saveError != null &&
            current.saveError != previous.saveError,
        listener: (context, state) =>
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.saveError!))),
        child: Scaffold(
          appBar: AppBar(
            title: const SectionHeader('Watchlists'),
            actions: const [_WatchlistActions()],
          ),
          body: BlocBuilder<WatchlistCubit, WatchlistState>(
            buildWhen: (previous, current) =>
                previous.status != current.status ||
                previous.lists != current.lists ||
                previous.selectedId != current.selectedId ||
                previous.saving != current.saving,
            builder: (context, state) => switch (state.status) {
              WatchlistStatus.loading => const Center(
                child: CircularProgressIndicator(),
              ),
              WatchlistStatus.failure => EmptyState(
                icon: Icons.error_outline,
                message: 'Could not load your watchlists.',
                action: AppButton(
                  label: 'Try again',
                  onPressed: context.read<WatchlistCubit>().load,
                ),
              ),
              WatchlistStatus.ready => _WatchlistContent(state: state),
            },
          ),
        ),
      );
}

enum _ListAction { create, rename, delete }

class _WatchlistActions extends StatelessWidget {
  const _WatchlistActions();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<WatchlistCubit, WatchlistState, (Watchlist?, bool)>(
        selector: (state) => (
          state.selected,
          state.saving || state.status != WatchlistStatus.ready,
        ),
        builder: (context, selection) {
          final (list, disabled) = selection;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (list != null)
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Add stocks',
                  onPressed: disabled ? null : () => _pickStocks(context, list),
                ),
              PopupMenuButton<_ListAction>(
                enabled: !disabled,
                tooltip: 'Manage watchlists',
                onSelected: (action) => _manage(context, action, list),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: _ListAction.create,
                    child: Text('New watchlist'),
                  ),
                  if (list != null) ...[
                    const PopupMenuItem(
                      value: _ListAction.rename,
                      child: Text('Rename watchlist'),
                    ),
                    const PopupMenuItem(
                      value: _ListAction.delete,
                      child: Text('Delete watchlist'),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      );
}

class _WatchlistContent extends StatelessWidget {
  const _WatchlistContent({required this.state});

  final WatchlistState state;

  @override
  Widget build(BuildContext context) {
    final list = state.selected;
    if (list == null) {
      return EmptyState(
        icon: Icons.bookmark_border,
        message: 'You have no watchlists yet.',
        action: AppButton(
          label: 'Create watchlist',
          onPressed: state.saving
              ? null
              : () => _manage(context, _ListAction.create, null),
        ),
      );
    }

    final cubit = context.read<WatchlistCubit>();
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.large),
          child: Row(
            spacing: AppSpacing.small,
            children: [
              for (final entry in state.lists)
                ChoiceChip(
                  key: ValueKey(entry.id),
                  label: Text(entry.name),
                  selected: entry.id == list.id,
                  onSelected: state.saving
                      ? null
                      : (selected) {
                          if (selected) cubit.select(entry.id);
                        },
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Expanded(
          child: list.symbols.isEmpty
              ? EmptyState(
                  icon: Icons.bookmark_border,
                  message: 'This watchlist is empty.',
                  action: AppButton(
                    label: 'Add stocks',
                    onPressed: state.saving
                        ? null
                        : () => _pickStocks(context, list),
                  ),
                )
              : _WatchlistStocks(list: list, saving: state.saving),
        ),
      ],
    );
  }
}

class _WatchlistStocks extends StatelessWidget {
  const _WatchlistStocks({required this.list, required this.saving});

  final Watchlist list;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WatchlistCubit>();
    final feed = context.read<MarketFeed>();
    return ReorderableListView.builder(
      key: PageStorageKey('watchlist-${list.id}'),
      buildDefaultDragHandles: false,
      itemCount: list.symbols.length,
      onReorderItem: (oldIndex, newIndex) =>
          cubit.reorder(list.id, oldIndex, newIndex),
      proxyDecorator: (child, _, _) =>
          Material(color: AppColors.surfaceRaised, elevation: 2, child: child),
      itemBuilder: (context, index) {
        final symbol = list.symbols[index];
        return Dismissible(
          key: ValueKey(symbol),
          direction: saving
              ? DismissDirection.none
              : DismissDirection.endToStart,
          background: const ColoredBox(
            color: AppColors.sell,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.large),
                child: Icon(Icons.delete_outline, color: AppColors.background),
              ),
            ),
          ),
          confirmDismiss: (_) async {
            // The repository stream removes the row when the write succeeds.
            await cubit.removeStock(list.id, symbol);
            return false;
          },
          child: Semantics(
            customSemanticsActions: {
              CustomSemanticsAction(label: 'Remove $symbol'): () =>
                  cubit.removeStock(list.id, symbol),
            },
            child: QuoteRow(
              symbol: symbol,
              quote: feed.quoteOf(symbol),
              onTap: () => context.push(AppRoutes.buyTicket(symbol)),
              trailing: ReorderableDragStartListener(
                index: index,
                enabled: !saving,
                child: Tooltip(
                  message: 'Reorder $symbol',
                  child: const Padding(
                    padding: EdgeInsets.all(AppSpacing.medium),
                    child: Icon(
                      Icons.drag_handle,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

Future<void> _pickStocks(BuildContext context, Watchlist list) async {
  final cubit = context.read<WatchlistCubit>();
  final selected = await showModalBottomSheet<Set<String>>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) =>
        StockPickerSheet(existingSymbols: list.symbols.toSet()),
  );
  if (context.mounted && selected != null) {
    await cubit.addStocks(list.id, selected);
  }
}

Future<void> _manage(
  BuildContext context,
  _ListAction action,
  Watchlist? list,
) async {
  final cubit = context.read<WatchlistCubit>();
  if (action == _ListAction.delete && list != null) {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete watchlist?'),
        content: Text('Delete “${list.name}” and all its saved stocks?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.sell),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (context.mounted && confirm == true) await cubit.delete(list.id);
    return;
  }

  final editing = action == _ListAction.rename;
  final name = await _askForName(context, editing ? list?.name : null);
  if (!context.mounted || name == null) return;
  if (editing && list != null) {
    await cubit.rename(list.id, name);
  } else {
    await cubit.create(name);
  }
}

Future<String?> _askForName(BuildContext context, String? initial) {
  final formKey = GlobalKey<FormState>();
  var name = initial ?? '';
  return showDialog<String>(
    context: context,
    builder: (context) {
      void submit() {
        if (formKey.currentState!.validate()) {
          Navigator.of(context).pop(name.trim());
        }
      }

      return AlertDialog(
        title: Text(initial == null ? 'New watchlist' : 'Rename watchlist'),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: initial,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Watchlist name'),
            textInputAction: TextInputAction.done,
            onChanged: (value) => name = value,
            onFieldSubmitted: (_) => submit(),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter a name' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: submit,
            child: Text(initial == null ? 'Create' : 'Save'),
          ),
        ],
      );
    },
  );
}
