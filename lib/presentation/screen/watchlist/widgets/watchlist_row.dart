import 'package:material_ui/material_ui.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/order_ticket/order_ticket_screen.dart';
import 'package:trading_app/presentation/screen/watchlist/watchlist_actions.dart';
import 'package:trading_app/presentation/ui/quote_builder.dart';
import 'package:trading_app/presentation/ui/quote_price_column.dart';
import 'package:trading_app/presentation/ui/stock_identity.dart';

/// Each row is tied to its stock, so when you drag rows around, every row
/// keeps showing its own stock's live price.
class WatchlistRow extends StatelessWidget {
  const WatchlistRow({
    super.key,
    required this.watchlistId,
    required this.symbol,
    required this.index,
  });

  final String watchlistId;
  final String symbol;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('$watchlistId/$symbol'),
      direction: DismissDirection.endToStart,
      background: _buildRemoveBackground(),
      onDismissed: (_) =>
          WatchlistActions.removeSymbol(context, watchlistId, symbol),
      child: ReorderableDelayedDragStartListener(
        index: index,
        child: Material(
          color: ColorManager.background,
          child: InkWell(
            onTap: () => OrderTicketScreen.open(context, symbol),
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                Space.xs,
                Space.md,
                Space.lg,
                Space.md,
              ),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: ColorManager.outline)),
              ),
              child: Row(
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: const SizedBox(
                      width: Sizes.touchTarget - Space.sm,
                      height: Sizes.touchTarget,
                      child: Icon(
                        Icons.drag_indicator_rounded,
                        color: ColorManager.textMuted,
                      ),
                    ),
                  ),
                  Expanded(child: StockIdentity(symbol: symbol)),
                  SizedBox(
                    width: Sizes.priceColumn,
                    child: QuoteBuilder(
                      symbol: symbol,
                      builder: (context, quote) =>
                          QuotePriceColumn(quote: quote),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildRemoveBackground() {
  return Container(
    color: ColorManager.loss.withValues(alpha: 0.16),
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.symmetric(horizontal: Space.xl),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.delete_outline_rounded,
          color: ColorManager.loss,
          size: 20,
        ),
        const SizedBox(width: Space.sm),
        Text(
          StringManager.remove,
          style: StyleManager.label.copyWith(
            color: ColorManager.loss,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
