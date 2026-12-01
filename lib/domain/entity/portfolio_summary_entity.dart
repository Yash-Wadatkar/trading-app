import 'package:equatable/equatable.dart';
import 'package:trading_app/domain/entity/holding_valuation_entity.dart';
import 'package:trading_app/domain/entity/money_entity.dart';

class PortfolioSummaryEntity extends Equatable {
  const PortfolioSummaryEntity({
    required this.invested,
    required this.currentValue,
  });

  factory PortfolioSummaryEntity.of(
    Iterable<HoldingValuationEntity> valuations,
  ) {
    var invested = const MoneyEntity.zero();
    var currentValue = const MoneyEntity.zero();
    for (final valuation in valuations) {
      invested += valuation.holding.invested;
      currentValue += valuation.currentValue;
    }
    return PortfolioSummaryEntity(
      invested: invested,
      currentValue: currentValue,
    );
  }

  static const empty = PortfolioSummaryEntity(
    invested: MoneyEntity.zero(),
    currentValue: MoneyEntity.zero(),
  );

  final MoneyEntity invested;
  final MoneyEntity currentValue;

  MoneyEntity get pnl => currentValue - invested;

  int get pnlBasisPoints => pnl.basisPointsOf(invested);

  @override
  List<Object> get props => [invested, currentValue];
}
