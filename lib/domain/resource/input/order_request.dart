import 'package:equatable/equatable.dart';
import 'package:trading_app/domain/entity/order_entity.dart';

class OrderRequest extends Equatable {
  const OrderRequest({
    required this.symbol,
    required this.side,
    required this.quantity,
  });

  final String symbol;
  final OrderSide side;
  final int quantity;

  @override
  List<Object> get props => [symbol, side, quantity];
}
