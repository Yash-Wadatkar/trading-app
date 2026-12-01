import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/order_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/order_ticket/cubit/order_ticket_cubit.dart';

class SubmitOrderButton extends StatelessWidget {
  const SubmitOrderButton({super.key});

  @override
  Widget build(BuildContext context) {
    final (side, quantity, canSubmit, submitting, symbol) = context.select(
      (OrderTicketCubit cubit) => (
        cubit.state.side,
        cubit.state.quantity,
        cubit.state.canSubmit,
        cubit.state.status == OrderTicketStatus.submitting,
        cubit.state.symbol,
      ),
    );
    final color = side == OrderSide.buy ? ColorManager.gain : ColorManager.loss;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.xl,
          Space.sm,
          Space.xl,
          Space.lg,
        ),
        child: FilledButton(
          onPressed: canSubmit
              ? context.read<OrderTicketCubit>().submitted
              : null,
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: ColorManager.onAccent,
            disabledBackgroundColor: ColorManager.surfaceRaised,
            disabledForegroundColor: ColorManager.textMuted,
            minimumSize: const Size.fromHeight(52),
            textStyle: StyleManager.title,
          ),
          child: submitting
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: ColorManager.onAccent,
                  ),
                )
              : Text(StringManager.submitOrder(side, quantity, symbol)),
        ),
      ),
    );
  }
}
