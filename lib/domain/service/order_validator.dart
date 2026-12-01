import 'package:trading_app/domain/entity/money_entity.dart';
import 'package:trading_app/domain/entity/order_entity.dart';

enum OrderIssue { insufficientFunds, insufficientHoldings }

/// The same checks are used for the live warning on the ticket and for the
/// real order, so the two can never disagree.
abstract final class OrderValidator {
  static OrderIssue? check({
    required OrderSide side,
    required int quantity,
    required MoneyEntity price,
    required MoneyEntity cash,
    required int heldQuantity,
  }) => switch (side) {
    OrderSide.buy =>
      price.times(quantity) > cash ? OrderIssue.insufficientFunds : null,
    OrderSide.sell =>
      quantity > heldQuantity ? OrderIssue.insufficientHoldings : null,
  };
}
