import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/holding_valuation_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/holdings/cubit/holdings_cubit.dart';
import 'package:trading_app/presentation/screen/order_ticket/order_ticket_screen.dart';
import 'package:trading_app/presentation/ui/price_flash.dart';
import 'package:trading_app/presentation/utils/formatters.dart';

/// Shows symbol, quantity × average cost, live LTP, current value and P&L.
/// Redraws only when this holding's own numbers change.
class HoldingRow extends StatelessWidget {
  const HoldingRow({super.key, required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HoldingsCubit, HoldingsState, HoldingValuationEntity?>(
      selector: (state) => state.valuations[symbol],
      builder: (context, valuation) {
        if (valuation == null) return const SizedBox.shrink();
        final holding = valuation.holding;
        final pnlColor = ColorManager.forChange(valuation.pnl);

        return InkWell(
          onTap: () => OrderTicketScreen.open(context, symbol),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.lg,
              vertical: Space.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(symbol, style: StyleManager.title),
                      const SizedBox(height: Space.xxs),
                      Text(
                        StringManager.holdingDetail(
                          holding.quantity,
                          holding.averageCost,
                        ),
                        style: StyleManager.priceSmall.copyWith(
                          color: ColorManager.textMuted,
                        ),
                      ),
                      const SizedBox(height: Space.xs),
                      PriceFlash(
                        quote: valuation.quote,
                        text: StringManager.ltpLabel(valuation.quote.ltp),
                        style: StyleManager.priceSmall.copyWith(
                          color: ColorManager.textSecondary,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.xs,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formatters.money(valuation.currentValue),
                      style: StyleManager.price,
                    ),
                    const SizedBox(height: Space.xxs),
                    Text(
                      Formatters.money(valuation.pnl, withPlus: true),
                      style: StyleManager.priceSmall.copyWith(color: pnlColor),
                    ),
                    Text(
                      Formatters.percent(valuation.pnlBasisPoints),
                      style: StyleManager.priceSmall.copyWith(color: pnlColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
