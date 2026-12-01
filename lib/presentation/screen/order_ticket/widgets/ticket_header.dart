import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/resource/constant/market_catalog.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/order_ticket/cubit/order_ticket_cubit.dart';
import 'package:trading_app/presentation/ui/change_label.dart';
import 'package:trading_app/presentation/ui/price_flash.dart';
import 'package:trading_app/presentation/utils/formatters.dart';

class TicketHeader extends StatelessWidget {
  const TicketHeader({super.key, required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final stock = MarketCatalog.bySymbol(symbol)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stock.sector.toUpperCase(),
                style: StyleManager.overline.copyWith(
                  color: ColorManager.accent,
                ),
              ),
              const SizedBox(height: Space.xs),
              Text(stock.symbol, style: StyleManager.display),
              Text(
                stock.name,
                style: StyleManager.body.copyWith(
                  color: ColorManager.textSecondary,
                ),
              ),
            ],
          ),
        ),
        BlocSelector<OrderTicketCubit, OrderTicketState, QuoteEntity?>(
          selector: (state) => state.quote,
          builder: (context, quote) => quote == null
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    PriceFlash(
                      quote: quote,
                      text: Formatters.money(quote.ltp),
                      style: StyleManager.headline.copyWith(
                        fontFamily: StyleManager.price.fontFamily,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: Space.xs + 2),
                      child: ChangeLabel(quote: quote),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
