import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/common/di/injection.dart';
import 'package:trading_app/domain/resource/constant/market_catalog.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/screen/order_confirmation/order_confirmation_screen.dart';
import 'package:trading_app/presentation/screen/order_ticket/cubit/order_ticket_cubit.dart';
import 'package:trading_app/presentation/screen/order_ticket/widgets/order_summary.dart';
import 'package:trading_app/presentation/screen/order_ticket/widgets/quantity_field.dart';
import 'package:trading_app/presentation/screen/order_ticket/widgets/side_toggle.dart';
import 'package:trading_app/presentation/screen/order_ticket/widgets/submit_order_button.dart';
import 'package:trading_app/presentation/screen/order_ticket/widgets/ticket_header.dart';
import 'package:trading_app/presentation/ui/empty_state.dart';

class OrderTicketScreen extends StatelessWidget {
  const OrderTicketScreen({super.key, required this.symbol});

  final String symbol;

  static Future<void> open(BuildContext context, String symbol) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OrderTicketScreen(symbol: symbol),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (MarketCatalog.bySymbol(symbol) == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(StringManager.orderTicket)),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: StringManager.orderTicket,
          message: StringManager.unknownStock,
        ),
      );
    }

    return BlocProvider(
      create: (_) => getIt<OrderTicketCubit>(param1: symbol)..start(),
      child: BlocListener<OrderTicketCubit, OrderTicketState>(
        listenWhen: (previous, current) {
          final isPlaced = current.status == OrderTicketStatus.placed;
          final statusChanged = previous.status != current.status;
          return isPlaced && statusChanged;
        },
        listener: (context, state) =>
            OrderConfirmationScreen.replace(context, state.receipt!),
        child: Scaffold(
          appBar: AppBar(title: const Text(StringManager.orderTicket)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              Space.xl,
              Space.sm,
              Space.xl,
              Space.xl,
            ),
            children: [
              TicketHeader(symbol: symbol),
              const SizedBox(height: Space.xl),
              const SideToggle(),
              const SizedBox(height: Space.xl),
              const QuantityField(),
              const SizedBox(height: Space.lg),
              const OrderSummary(),
            ],
          ),
          bottomNavigationBar: const SubmitOrderButton(),
        ),
      ),
    );
  }
}
