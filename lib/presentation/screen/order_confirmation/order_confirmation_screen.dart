import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/order_entity.dart';
import 'package:trading_app/domain/entity/order_receipt_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/shell/cubit/shell_cubit.dart';
import 'package:trading_app/presentation/utils/formatters.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key, required this.receipt});

  final OrderReceiptEntity receipt;

  /// Replaces the ticket so back navigation can't resubmit the order.
  static Future<void> replace(
    BuildContext context,
    OrderReceiptEntity receipt,
  ) => Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(
      builder: (_) => OrderConfirmationScreen(receipt: receipt),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final order = receipt.order;
    final holding = receipt.holdingAfter;
    final color = order.side == OrderSide.buy
        ? ColorManager.gain
        : ColorManager.loss;

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: Space.xl),
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, size: 32, color: color),
          ),
          const SizedBox(height: Space.xl),
          Text(
            StringManager.orderExecuted.toUpperCase(),
            style: StyleManager.overline.copyWith(color: color),
          ),
          const SizedBox(height: Space.xs),
          Text(
            StringManager.orderHeadline(
              order.side,
              order.quantity,
              order.symbol,
            ),
            style: StyleManager.display,
          ),
          const SizedBox(height: Space.xl),
          _buildDetailRow(
            label: StringManager.executedPrice,
            value: Formatters.money(order.price),
          ),
          _buildDetailRow(
            label: StringManager.quantity,
            value: Formatters.quantity(order.quantity),
          ),
          _buildDetailRow(
            label: StringManager.orderValue,
            value: Formatters.money(order.value),
          ),
          const Divider(height: Space.xl),
          _buildDetailRow(
            label: StringManager.availableCash,
            value: Formatters.money(receipt.cashAfter),
          ),
          _buildDetailRow(
            label: StringManager.positionAfter,
            value: holding == null
                ? StringManager.positionClosed
                : StringManager.position(holding.quantity, holding.averageCost),
          ),
          const Divider(height: Space.xl),
          _buildDetailRow(
            label: StringManager.placedAt,
            value: Formatters.timestamp(order.placedAt),
          ),
          _buildDetailRow(label: StringManager.orderId, value: order.id),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.xl,
            Space.sm,
            Space.xl,
            Space.lg,
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(StringManager.done),
                ),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: FilledButton(
                  onPressed: () => _viewHoldings(context),
                  child: const Text(StringManager.viewHoldings),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _viewHoldings(BuildContext context) {
    context.read<ShellCubit>().tabSelected(ShellTab.holdings);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

Widget _buildDetailRow({required String label, required String value}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: StyleManager.label.copyWith(
              color: ColorManager.textSecondary,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: StyleManager.price,
          ),
        ),
      ],
    ),
  );
}
