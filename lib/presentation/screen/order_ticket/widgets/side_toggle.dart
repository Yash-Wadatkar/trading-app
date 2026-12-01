import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/order_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/order_ticket/cubit/order_ticket_cubit.dart';

class SideToggle extends StatelessWidget {
  const SideToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = context.select(
      (OrderTicketCubit cubit) => cubit.state.side,
    );
    return Container(
      padding: const EdgeInsets.all(Space.xs),
      decoration: BoxDecoration(
        color: ColorManager.surface,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: ColorManager.outline),
      ),
      child: Row(
        children: [
          for (final side in OrderSide.values)
            Expanded(
              child: _buildSideOption(
                context,
                side: side,
                selected: side == selected,
              ),
            ),
        ],
      ),
    );
  }
}

Widget _buildSideOption(
  BuildContext context, {
  required OrderSide side,
  required bool selected,
}) {
  final color = side == OrderSide.buy ? ColorManager.gain : ColorManager.loss;
  return AnimatedContainer(
    duration: Motion.fast,
    height: 44,
    decoration: BoxDecoration(
      color: selected ? color.withValues(alpha: 0.16) : Colors.transparent,
      borderRadius: BorderRadius.circular(Radii.sm),
      border: Border.all(
        color: selected ? color.withValues(alpha: 0.6) : Colors.transparent,
      ),
    ),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.sm),
        onTap: () => context.read<OrderTicketCubit>().sideSelected(side),
        child: Center(
          child: Text(
            side == OrderSide.buy ? StringManager.buy : StringManager.sell,
            style: StyleManager.title.copyWith(
              color: selected ? color : ColorManager.textMuted,
            ),
          ),
        ),
      ),
    ),
  );
}
