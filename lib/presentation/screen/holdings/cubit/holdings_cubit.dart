import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/domain/entity/holding_valuation_entity.dart';
import 'package:trading_app/domain/entity/money_entity.dart';
import 'package:trading_app/domain/entity/portfolio_entity.dart';
import 'package:trading_app/domain/entity/portfolio_summary_entity.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';
import 'package:trading_app/domain/usecase/market/observe_quotes_usecase.dart';
import 'package:trading_app/domain/usecase/portfolio/observe_portfolio_usecase.dart';

part 'holdings_state.dart';

/// Works out every row, the summary totals and the sort order from the same
/// set of prices, so the totals always match the rows on screen.
class HoldingsCubit extends Cubit<HoldingsState> {
  HoldingsCubit(this._observeQuotes, this._observePortfolio)
    : super(const HoldingsState());

  final ObserveQuotesUseCase _observeQuotes;
  final ObservePortfolioUseCase _observePortfolio;

  StreamSubscription<Map<String, QuoteEntity>>? _quotesSubscription;
  StreamSubscription<PortfolioEntity>? _portfolioSubscription;
  Map<String, QuoteEntity> _quotes = const {};
  PortfolioEntity? _portfolio;

  void start() {
    _quotesSubscription ??= _observeQuotes(const NoParams()).listen((quotes) {
      _quotes = quotes;
      _recalculate();
    });
    _portfolioSubscription ??= _observePortfolio(const NoParams()).listen((
      portfolio,
    ) {
      _portfolio = portfolio;
      _recalculate();
    });
  }

  void sortSelected(HoldingsSort sort) {
    if (sort == state.sort) return;
    emit(state.copyWith(sort: sort));
    _recalculate();
  }

  void _recalculate() {
    final portfolio = _portfolio;
    if (portfolio == null) return;

    final valuations = <String, HoldingValuationEntity>{
      for (final holding in portfolio.holdings.values)
        if (_quotes[holding.symbol] case final quote?)
          holding.symbol: HoldingValuationEntity(
            holding: holding,
            quote: quote,
          ),
    };
    final ordered = valuations.values.toList()..sort(_comparator(state.sort));

    emit(
      state.copyWith(
        status: HoldingsStatus.ready,
        valuations: valuations,
        symbols: [for (final valuation in ordered) valuation.symbol],
        summary: PortfolioSummaryEntity.of(valuations.values),
        cash: portfolio.cash,
      ),
    );
  }

  static Comparator<HoldingValuationEntity> _comparator(HoldingsSort sort) =>
      switch (sort) {
        HoldingsSort.pnl => (a, b) => _orBySymbol(b.pnl.compareTo(a.pnl), a, b),
        HoldingsSort.value => (a, b) => _orBySymbol(
          b.currentValue.compareTo(a.currentValue),
          a,
          b,
        ),
        HoldingsSort.symbol => (a, b) => a.symbol.compareTo(b.symbol),
      };

  static int _orBySymbol(
    int order,
    HoldingValuationEntity a,
    HoldingValuationEntity b,
  ) => order != 0 ? order : a.symbol.compareTo(b.symbol);

  @override
  Future<void> close() async {
    await _quotesSubscription?.cancel();
    await _portfolioSubscription?.cancel();
    return super.close();
  }
}
