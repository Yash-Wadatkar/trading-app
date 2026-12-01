import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/stock_entity.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/screen/order_ticket/order_ticket_screen.dart';
import 'package:trading_app/presentation/ui/quote_builder.dart';
import 'package:trading_app/presentation/ui/quote_price_column.dart';
import 'package:trading_app/presentation/ui/stock_identity.dart';

class MarketRow extends StatelessWidget {
  const MarketRow({super.key, required this.stock});

  final StockEntity stock;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => OrderTicketScreen.open(context, stock.symbol),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.lg,
          vertical: Space.md,
        ),
        child: Row(
          children: [
            Expanded(child: StockIdentity(symbol: stock.symbol)),
            SizedBox(
              width: Sizes.priceColumn,
              child: QuoteBuilder(
                symbol: stock.symbol,
                builder: (context, quote) => QuotePriceColumn(quote: quote),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
