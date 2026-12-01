import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/watchlist_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/watchlist/cubit/watchlists_cubit.dart';
import 'package:trading_app/presentation/screen/watchlist/watchlist_actions.dart';

enum _WatchlistMenu { rename, delete }

class WatchlistHeader extends StatelessWidget {
  const WatchlistHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<WatchlistsCubit, WatchlistsState, WatchlistEntity?>(
      selector: (state) => state.selected,
      builder: (context, selected) => Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.lg,
          Space.xl,
          Space.sm,
          Space.lg,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    StringManager.watchlistOverline,
                    style: StyleManager.overline.copyWith(
                      color: ColorManager.accent,
                    ),
                  ),
                  const SizedBox(height: Space.xs + Space.xxs),
                  Text(
                    StringManager.watchlistTitle,
                    style: StyleManager.display,
                  ),
                ],
              ),
            ),
            if (selected != null) ...[
              OutlinedButton.icon(
                onPressed: () =>
                    WatchlistActions.manageStocks(context, selected),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text(StringManager.manage),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: Space.md),
                ),
              ),
              PopupMenuButton<_WatchlistMenu>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: ColorManager.textMuted,
                ),
                onSelected: (action) => switch (action) {
                  _WatchlistMenu.rename => WatchlistActions.rename(
                    context,
                    selected,
                  ),
                  _WatchlistMenu.delete => WatchlistActions.delete(
                    context,
                    selected,
                  ),
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: _WatchlistMenu.rename,
                    child: Text(StringManager.rename),
                  ),
                  const PopupMenuItem(
                    value: _WatchlistMenu.delete,
                    child: Text(
                      StringManager.delete,
                      style: TextStyle(color: ColorManager.loss),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
