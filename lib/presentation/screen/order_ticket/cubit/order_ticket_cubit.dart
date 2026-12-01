import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/domain/resource/input/order_request.dart';
import 'package:trading_app/domain/entity/money_entity.dart';
import 'package:trading_app/domain/entity/order_entity.dart';
import 'package:trading_app/domain/entity/order_receipt_entity.dart';
import 'package:trading_app/domain/entity/portfolio_entity.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';
import 'package:trading_app/domain/service/order_validator.dart';
import 'package:trading_app/domain/service/quantity_parser.dart';
import 'package:trading_app/domain/usecase/market/observe_quotes_usecase.dart';
import 'package:trading_app/domain/usecase/portfolio/observe_portfolio_usecase.dart';
import 'package:trading_app/domain/usecase/portfolio/place_order_usecase.dart';

part 'order_ticket_state.dart';

class OrderTicketCubit extends Cubit<OrderTicketState> {
  OrderTicketCubit(
    String symbol,
    this._observeQuotes,
    this._observePortfolio,
    this._placeOrder,
  ) : super(OrderTicketState(symbol: symbol));

  final ObserveQuotesUseCase _observeQuotes;
  final ObservePortfolioUseCase _observePortfolio;
  final PlaceOrderUseCase _placeOrder;

  StreamSubscription<Map<String, QuoteEntity>>? _quotesSubscription;
  StreamSubscription<PortfolioEntity>? _portfolioSubscription;

  void start() {
    _quotesSubscription ??= _observeQuotes(const NoParams()).listen((quotes) {
      final quote = quotes[state.symbol];
      if (quote != null) emit(state.copyWith(quote: () => quote));
    });
    _portfolioSubscription ??= _observePortfolio(const NoParams()).listen(
      (portfolio) => emit(
        state.copyWith(
          cash: portfolio.cash,
          heldQuantity: portfolio.heldQuantity(state.symbol),
        ),
      ),
    );
  }

  void sideSelected(OrderSide side) =>
      emit(state.copyWith(side: side, failure: () => null));

  void quantityChanged(String input) =>
      emit(state.copyWith(quantityInput: input, failure: () => null));

  Future<void> submitted() async {
    final quantity = state.quantity;
    if (!state.canSubmit || quantity == null) return;

    emit(
      state.copyWith(status: OrderTicketStatus.submitting, failure: () => null),
    );
    final result = await _placeOrder(
      OrderRequest(symbol: state.symbol, side: state.side, quantity: quantity),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: OrderTicketStatus.editing,
          failure: () => failure,
        ),
      ),
      (receipt) => emit(
        state.copyWith(status: OrderTicketStatus.placed, receipt: receipt),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _quotesSubscription?.cancel();
    await _portfolioSubscription?.cancel();
    return super.close();
  }
}
