import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/common/di/injection.dart';
import 'package:trading_app/domain/entity/order_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/order_history/cubit/order_history_cubit.dart';
import 'package:trading_app/presentation/ui/empty_state.dart';
import 'package:trading_app/presentation/utils/formatters.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const OrderHistoryScreen()));

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OrderHistoryCubit>()..start(),
      child: Scaffold(
        appBar: AppBar(title: const Text(StringManager.orderHistory)),
        body: BlocBuilder<OrderHistoryCubit, List<OrderEntity>>(
          builder: (context, orders) => orders.isEmpty
              ? const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: StringManager.noOrdersTitle,
                  message: StringManager.noOrdersMessage,
                )
              : ListView.separated(
                  itemCount: orders.length,
                  itemBuilder: (_, index) => _buildOrderRow(orders[index]),
                  separatorBuilder: (_, _) =>
                      const Divider(indent: Space.lg, endIndent: Space.lg),
                ),
        ),
      ),
    );
  }
}

Widget _buildOrderRow(OrderEntity order) {
  final isBuy = order.side == OrderSide.buy;
  final color = isBuy ? ColorManager.gain : ColorManager.loss;
  return Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: Space.lg,
      vertical: Space.md,
    ),
    child: Row(
      children: [
        Container(
          width: 44,
          padding: const EdgeInsets.symmetric(vertical: Space.xs),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(Radii.xs),
          ),
          child: Text(
            (isBuy ? StringManager.buy : StringManager.sell).toUpperCase(),
            style: StyleManager.overline.copyWith(
              color: color,
              letterSpacing: 0.8,
            ),
          ),
        ),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(order.symbol, style: StyleManager.title),
              const SizedBox(height: Space.xxs),
              Text(
                Formatters.timestamp(order.placedAt),
                style: StyleManager.caption.copyWith(
                  color: ColorManager.textMuted,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(Formatters.money(order.value), style: StyleManager.price),
            const SizedBox(height: Space.xxs),
            Text(
              '${Formatters.quantity(order.quantity)} @ '
              '${Formatters.money(order.price)}',
              style: StyleManager.priceSmall.copyWith(
                color: ColorManager.textSecondary,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
