import 'package:equatable/equatable.dart';
import 'package:trading_app/domain/entity/money_entity.dart';

enum OrderSide { buy, sell }

class OrderEntity extends Equatable {
  const OrderEntity({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.placedAt,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;

  /// The LTP the order executed at.
  final MoneyEntity price;
  final DateTime placedAt;

  MoneyEntity get value => price.times(quantity);

  @override
  List<Object> get props => [id, symbol, side, quantity, price, placedAt];
}
