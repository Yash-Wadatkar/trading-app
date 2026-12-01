import 'package:equatable/equatable.dart';
import 'package:trading_app/domain/entity/holding_entity.dart';
import 'package:trading_app/domain/entity/money_entity.dart';
import 'package:trading_app/domain/entity/order_entity.dart';

class OrderReceiptEntity extends Equatable {
  const OrderReceiptEntity({
    required this.order,
    required this.cashAfter,
    required this.holdingAfter,
  });

  final OrderEntity order;
  final MoneyEntity cashAfter;

  /// Null when a sell closed the position.
  final HoldingEntity? holdingAfter;

  @override
  List<Object?> get props => [order, cashAfter, holdingAfter];
}
