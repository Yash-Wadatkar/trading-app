import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/resource/constant/market_catalog.dart';
import 'package:trading_app/domain/entity/stock_entity.dart';
import 'package:trading_app/domain/entity/watchlist_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/watchlist/cubit/watchlists_cubit.dart';
import 'package:trading_app/presentation/ui/change_label.dart';
import 'package:trading_app/presentation/ui/quote_builder.dart';
import 'package:trading_app/presentation/ui/stock_identity.dart';
import 'package:trading_app/presentation/utils/formatters.dart';

/// Lists all 10 stocks with a checkbox; ticked means on the list. Tapping a
/// row adds or removes it immediately, so there is nothing to "apply".
class ManageStocksSheet extends StatelessWidget {
  const ManageStocksSheet({super.key, required this.watchlistId});

  final String watchlistId;

  static Future<void> show(BuildContext context, String watchlistId) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => ManageStocksSheet(watchlistId: watchlistId),
      );

  @override
  Widget build(BuildContext context) {
    const stocks = MarketCatalog.stocks;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.4,
      maxChildSize: 0.94,
      builder: (context, scrollController) => Column(
        children: [
          BlocSelector<WatchlistsCubit, WatchlistsState, WatchlistEntity?>(
            selector: (state) => state.watchlistById(watchlistId),
            builder: (context, watchlist) => Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xl,
                0,
                Space.xl,
                Space.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      StringManager.manageTitle(watchlist?.name ?? ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StyleManager.headline,
                    ),
                  ),
                  Text(
                    StringManager.pickerSelection(
                      watchlist?.length ?? 0,
                      stocks.length,
                    ),
                    style: StyleManager.priceSmall.copyWith(
                      color: ColorManager.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + Space.md,
              ),
              itemCount: stocks.length,
              itemBuilder: (context, index) => _buildStockTile(
                watchlistId: watchlistId,
                stock: stocks[index],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildStockTile({
  required String watchlistId,
  required StockEntity stock,
}) {
  return BlocSelector<WatchlistsCubit, WatchlistsState, bool>(
    selector: (state) =>
        state.watchlistById(watchlistId)?.contains(stock.symbol) ?? false,
    builder: (context, isOnList) {
      final cubit = context.read<WatchlistsCubit>();
      return InkWell(
        onTap: () => isOnList
            ? cubit.symbolRemoved(watchlistId, stock.symbol)
            : cubit.symbolAdded(watchlistId, stock.symbol),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.xl,
            vertical: Space.md,
          ),
          child: Row(
            children: [
              _buildCheckMark(checked: isOnList),
              const SizedBox(width: Space.lg),
              Expanded(child: StockIdentity(symbol: stock.symbol)),
              QuoteBuilder(
                symbol: stock.symbol,
                builder: (context, quote) => Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formatters.money(quote.ltp),
                      style: StyleManager.price,
                    ),
                    ChangeLabel(quote: quote),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _buildCheckMark({required bool checked}) {
  return AnimatedContainer(
    duration: Motion.fast,
    width: Sizes.checkBox,
    height: Sizes.checkBox,
    decoration: BoxDecoration(
      color: checked ? ColorManager.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(Radii.sm - 2),
      border: Border.all(
        color: checked ? ColorManager.accent : ColorManager.outlineStrong,
        width: 1.5,
      ),
    ),
    child: AnimatedOpacity(
      duration: Motion.fast,
      opacity: checked ? 1 : 0,
      child: const Icon(
        Icons.check_rounded,
        size: 16,
        color: ColorManager.onAccent,
      ),
    ),
  );
}
