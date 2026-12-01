import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/order_ticket/cubit/order_ticket_cubit.dart';

/// Lets the user type anything, so a wrong entry like 1.5, -3 or 0 gets a
/// clear message under the field instead of the keyboard silently
/// ignoring it.
class QuantityField extends StatelessWidget {
  const QuantityField({super.key});

  @override
  Widget build(BuildContext context) {
    final issue = context.select(
      (OrderTicketCubit cubit) => cubit.state.quantityIssue,
    );
    return TextFormField(
      autofocus: true,
      keyboardType: const TextInputType.numberWithOptions(
        signed: true,
        decimal: true,
      ),
      textInputAction: TextInputAction.done,
      style: StyleManager.price.copyWith(fontSize: 18),
      decoration: InputDecoration(
        labelText: StringManager.quantity,
        hintText: StringManager.quantityHint,
        labelStyle: StyleManager.label.copyWith(
          color: ColorManager.textSecondary,
        ),
        errorText: StringManager.quantityIssue(issue),
        errorStyle: StyleManager.caption.copyWith(color: ColorManager.loss),
        errorMaxLines: 2,
      ),
      onChanged: context.read<OrderTicketCubit>().quantityChanged,
      onFieldSubmitted: (_) => context.read<OrderTicketCubit>().submitted(),
    );
  }
}
