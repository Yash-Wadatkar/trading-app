import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';
import 'package:trading_app/presentation/screen/market/cubit/market_cubit.dart';

/// Redraws only when the price of [symbol] changes, so a new TCS price
/// never redraws the RELIANCE row.
class QuoteBuilder extends StatelessWidget {
  const QuoteBuilder({super.key, required this.symbol, required this.builder});

  final String symbol;
  final Widget Function(BuildContext context, QuoteEntity quote) builder;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MarketCubit, MarketState, QuoteEntity?>(
      selector: (state) => state.quotes[symbol],
      builder: (context, quote) =>
          quote == null ? const SizedBox.shrink() : builder(context, quote),
    );
  }
}
