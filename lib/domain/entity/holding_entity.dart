import 'package:equatable/equatable.dart';
import 'package:trading_app/domain/entity/money_entity.dart';

/// Stores the total money put in, not the average price. The average is
/// worked out from the total when needed, so it stays exact no matter how
/// many times you buy or sell.
class HoldingEntity extends Equatable {
  const HoldingEntity({
    required this.symbol,
    required this.quantity,
    required this.invested,
  });

  final String symbol;
  final int quantity;
  final MoneyEntity invested;

  MoneyEntity get averageCost => invested.dividedBy(quantity);

  HoldingEntity bought(int shares, MoneyEntity price) => HoldingEntity(
    symbol: symbol,
    quantity: quantity + shares,
    invested: invested + price.times(shares),
  );

  /// Returns null once every share is sold. Selling some shares reduces the
  /// money put in by the same share, so the average price of the shares
  /// you still hold doesn't change.
  HoldingEntity? sold(int shares) {
    if (shares >= quantity) return null;
    final remaining = quantity - shares;
    return HoldingEntity(
      symbol: symbol,
      quantity: remaining,
      invested: invested.scaled(remaining, quantity),
    );
  }

  @override
  List<Object> get props => [symbol, quantity, invested];
}
