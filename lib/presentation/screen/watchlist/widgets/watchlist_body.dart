import 'dart:ui' show lerpDouble;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/watchlist_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/watchlist/cubit/watchlists_cubit.dart';
import 'package:trading_app/presentation/screen/watchlist/watchlist_actions.dart';
import 'package:trading_app/presentation/screen/watchlist/widgets/watchlist_row.dart';
import 'package:trading_app/presentation/ui/empty_state.dart';

class WatchlistBody extends StatelessWidget {
  const WatchlistBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<WatchlistsCubit, WatchlistsState, WatchlistEntity?>(
      selector: (state) => state.selected,
      builder: (context, watchlist) {
        if (watchlist == null) return const SizedBox.shrink();
        if (watchlist.isEmpty) {
          return EmptyState(
            icon: Icons.playlist_add_rounded,
            title: StringManager.emptyWatchlistTitle,
            message: StringManager.emptyWatchlistMessage,
            actionLabel: StringManager.addStocks,
            onAction: () => WatchlistActions.manageStocks(context, watchlist),
          );
        }
        return _buildReorderableSymbols(context, watchlist);
      },
    );
  }
}

Widget _buildReorderableSymbols(
  BuildContext context,
  WatchlistEntity watchlist,
) {
  final symbols = watchlist.symbols;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.lg,
          Space.lg,
          Space.lg,
          Space.xs,
        ),
        child: Text(
          '${StringManager.stockCount(watchlist.length)} · '
          '${StringManager.reorderHint}',
          style: StyleManager.caption.copyWith(color: ColorManager.textMuted),
        ),
      ),
      Expanded(
        child: ReorderableListView.builder(
          key: PageStorageKey('watchlist-${watchlist.id}'),
          buildDefaultDragHandles: false,
          padding: const EdgeInsets.only(bottom: Space.xl),
          itemCount: symbols.length,
          proxyDecorator: (child, _, animation) => AnimatedBuilder(
            animation: animation,
            builder: (context, child) => Material(
              elevation: lerpDouble(0, 8, animation.value)!,
              color: ColorManager.surfaceRaised,
              shadowColor: Colors.black54,
              borderRadius: BorderRadius.circular(Radii.md),
              child: child,
            ),
            child: child,
          ),
          onReorderItem: (from, to) => context
              .read<WatchlistsCubit>()
              .symbolMoved(watchlist.id, from, to),
          itemBuilder: (context, index) => WatchlistRow(
            key: ValueKey(symbols[index]),
            watchlistId: watchlist.id,
            symbol: symbols[index],
            index: index,
          ),
        ),
      ),
    ],
  );
}
