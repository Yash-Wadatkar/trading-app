part of 'holdings_cubit.dart';

enum HoldingsStatus { loading, ready }

enum HoldingsSort { pnl, value, symbol }

class HoldingsState extends Equatable {
  const HoldingsState({
    this.status = HoldingsStatus.loading,
    this.sort = HoldingsSort.pnl,
    this.valuations = const {},
    this.symbols = const [],
    this.summary = PortfolioSummaryEntity.empty,
    this.cash = const MoneyEntity.zero(),
  });

  final HoldingsStatus status;
  final HoldingsSort sort;
  final Map<String, HoldingValuationEntity> valuations;

  /// Held symbols in the current sort order.
  final List<String> symbols;
  final PortfolioSummaryEntity summary;
  final MoneyEntity cash;

  bool get isEmpty => symbols.isEmpty;

  HoldingsState copyWith({
    HoldingsStatus? status,
    HoldingsSort? sort,
    Map<String, HoldingValuationEntity>? valuations,
    List<String>? symbols,
    PortfolioSummaryEntity? summary,
    MoneyEntity? cash,
  }) => HoldingsState(
    status: status ?? this.status,
    sort: sort ?? this.sort,
    valuations: valuations ?? this.valuations,
    symbols: symbols ?? this.symbols,
    summary: summary ?? this.summary,
    cash: cash ?? this.cash,
  );

  @override
  List<Object> get props => [status, sort, valuations, symbols, summary, cash];
}
