import 'package:equatable/equatable.dart';
import 'package:trading_app/domain/entity/holding_entity.dart';
import 'package:trading_app/domain/entity/money_entity.dart';
import 'package:trading_app/domain/entity/order_entity.dart';

/// Wallet cash, holdings and order history, always changed together.
class PortfolioEntity extends Equatable {
  const PortfolioEntity({
    required this.cash,
    this.holdings = const {},
    this.orders = const [],
  });

  final MoneyEntity cash;
  final Map<String, HoldingEntity> holdings;

  /// Newest first.
  final List<OrderEntity> orders;

  int heldQuantity(String symbol) => holdings[symbol]?.quantity ?? 0;

  /// Applies an order that has already passed validation.
  PortfolioEntity withExecuted(OrderEntity order) {
    final nextHoldings = Map.of(holdings);
    final current = holdings[order.symbol];

    switch (order.side) {
      case OrderSide.buy:
        final base =
            current ??
            HoldingEntity(
              symbol: order.symbol,
              quantity: 0,
              invested: const MoneyEntity.zero(),
            );
        nextHoldings[order.symbol] = base.bought(order.quantity, order.price);
      case OrderSide.sell:
        final remaining = current?.sold(order.quantity);
        if (remaining == null) {
          nextHoldings.remove(order.symbol);
        } else {
          nextHoldings[order.symbol] = remaining;
        }
    }

    return PortfolioEntity(
      cash: order.side == OrderSide.buy
          ? cash - order.value
          : cash + order.value,
      holdings: Map.unmodifiable(nextHoldings),
      orders: List.unmodifiable([order, ...orders]),
    );
  }

  @override
  List<Object> get props => [cash, holdings, orders];
}
