import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/order_entity.dart';
import 'package:trading_app/domain/service/order_validator.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/order_ticket/cubit/order_ticket_cubit.dart';
import 'package:trading_app/presentation/ui/price_flash.dart';
import 'package:trading_app/presentation/utils/formatters.dart';

/// Shows what the order will cost, updated every time the price changes.
class OrderSummary extends StatelessWidget {
  const OrderSummary({super.key});

  static const _placeholder = '—';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderTicketCubit, OrderTicketState>(
      builder: (context, state) {
        final quote = state.quote;
        final value = state.orderValue;
        final quantity = state.quantity ?? 0;
        final isBuy = state.side == OrderSide.buy;
        final issueMessage = switch (state.orderIssue) {
          null => null,
          OrderIssue.insufficientFunds => StringManager.insufficientFunds(
            value!,
            state.cash,
          ),
          OrderIssue.insufficientHoldings => StringManager.insufficientHoldings(
            state.symbol,
            state.heldQuantity,
          ),
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(Space.lg),
              decoration: BoxDecoration(
                color: ColorManager.surface,
                borderRadius: BorderRadius.circular(Radii.md),
                border: Border.all(color: ColorManager.outline),
              ),
              child: Column(
                children: [
                  _buildSummaryRow(
                    label: StringManager.marketPrice,
                    value: quote == null
                        ? const Text(_placeholder)
                        : PriceFlash(
                            quote: quote,
                            text: Formatters.money(quote.ltp),
                            style: StyleManager.price,
                            padding: const EdgeInsets.symmetric(
                              horizontal: Space.xs,
                            ),
                          ),
                  ),
                  _buildSummaryRow(
                    label: StringManager.orderValue,
                    value: _buildAmount(
                      value == null ? _placeholder : Formatters.money(value),
                      emphasised: true,
                    ),
                  ),
                  const Divider(height: Space.xl),
                  if (isBuy) ...[
                    _buildSummaryRow(
                      label: StringManager.availableCash,
                      value: _buildAmount(Formatters.money(state.cash)),
                    ),
                    _buildSummaryRow(
                      label: StringManager.cashAfter,
                      value: _buildAmount(
                        value == null
                            ? _placeholder
                            : Formatters.money(state.cash - value),
                      ),
                    ),
                  ] else ...[
                    _buildSummaryRow(
                      label: StringManager.sharesHeld,
                      value: _buildAmount(
                        Formatters.quantity(state.heldQuantity),
                      ),
                    ),
                    _buildSummaryRow(
                      label: StringManager.sharesAfter,
                      value: _buildAmount(
                        Formatters.quantity(state.heldQuantity - quantity),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (issueMessage != null)
              _buildInlineError(issueMessage)
            else if (state.failure != null)
              _buildInlineError(StringManager.failure(state.failure!)),
            const SizedBox(height: Space.md),
            Text(
              StringManager.marketOrderNote,
              style: StyleManager.caption.copyWith(
                color: ColorManager.textMuted,
              ),
            ),
          ],
        );
      },
    );
  }
}

Widget _buildAmount(String text, {bool emphasised = false}) => Text(
  text,
  style: StyleManager.price.copyWith(
    fontSize: emphasised ? 17 : null,
    fontWeight: emphasised ? FontWeight.w600 : null,
  ),
);

Widget _buildSummaryRow({required String label, required Widget value}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.xs),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: StyleManager.label.copyWith(
              color: ColorManager.textSecondary,
            ),
          ),
        ),
        value,
      ],
    ),
  );
}

Widget _buildInlineError(String message) {
  return Padding(
    padding: const EdgeInsets.only(top: Space.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.error_outline_rounded,
          size: 18,
          color: ColorManager.loss,
        ),
        const SizedBox(width: Space.sm),
        Expanded(
          child: Text(
            message,
            style: StyleManager.label.copyWith(color: ColorManager.loss),
          ),
        ),
      ],
    ),
  );
}
