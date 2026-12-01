import 'package:equatable/equatable.dart';
import 'package:trading_app/domain/entity/holding_entity.dart';
import 'package:trading_app/domain/entity/money_entity.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';

class HoldingValuationEntity extends Equatable {
  const HoldingValuationEntity({required this.holding, required this.quote});

  final HoldingEntity holding;
  final QuoteEntity quote;

  String get symbol => holding.symbol;

  MoneyEntity get currentValue => quote.ltp.times(holding.quantity);

  MoneyEntity get pnl => currentValue - holding.invested;

  int get pnlBasisPoints => pnl.basisPointsOf(holding.invested);

  @override
  List<Object> get props => [holding, quote];
}
