import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/watchlist_entity.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/screen/watchlist/cubit/watchlists_cubit.dart';
import 'package:trading_app/presentation/screen/watchlist/widgets/delete_watchlist_dialog.dart';
import 'package:trading_app/presentation/screen/watchlist/widgets/manage_stocks_sheet.dart';
import 'package:trading_app/presentation/screen/watchlist/widgets/watchlist_name_dialog.dart';
import 'package:trading_app/presentation/utils/snack_bar_extension.dart';

/// User flows shared by the header, tab strip and empty states.
abstract final class WatchlistActions {
  static Future<void> create(BuildContext context) async {
    final cubit = context.read<WatchlistsCubit>();
    final name = await WatchlistNameDialog.show(
      context,
      title: StringManager.newWatchlist,
      confirmLabel: StringManager.create,
      validator: (value) =>
          StringManager.watchlistNameIssue(cubit.validateName(value)),
    );
    if (name != null) cubit.watchlistCreated(name);
  }

  static Future<void> rename(
    BuildContext context,
    WatchlistEntity watchlist,
  ) async {
    final cubit = context.read<WatchlistsCubit>();
    final name = await WatchlistNameDialog.show(
      context,
      title: StringManager.renameWatchlist,
      confirmLabel: StringManager.save,
      initialName: watchlist.name,
      validator: (value) => StringManager.watchlistNameIssue(
        cubit.validateName(value, excludeId: watchlist.id),
      ),
    );
    if (name != null) cubit.watchlistRenamed(watchlist.id, name);
  }

  static Future<void> delete(
    BuildContext context,
    WatchlistEntity watchlist,
  ) async {
    final cubit = context.read<WatchlistsCubit>();
    final confirmed = await DeleteWatchlistDialog.show(context, watchlist.name);
    if (confirmed) cubit.watchlistDeleted(watchlist.id);
  }

  static Future<void> manageStocks(
    BuildContext context,
    WatchlistEntity watchlist,
  ) => ManageStocksSheet.show(context, watchlist.id);

  static void removeSymbol(
    BuildContext context,
    String watchlistId,
    String symbol,
  ) {
    final cubit = context.read<WatchlistsCubit>();
    final index = cubit.symbolRemoved(watchlistId, symbol);
    if (index == null) return;
    context.showMessage(
      StringManager.removedSymbol(symbol),
      actionLabel: StringManager.undo,
      onAction: () => cubit.symbolRestored(watchlistId, symbol, index),
    );
  }
}
