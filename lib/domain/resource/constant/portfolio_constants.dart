import 'package:trading_app/domain/entity/money_entity.dart';
import 'package:trading_app/domain/entity/portfolio_entity.dart';

abstract final class PortfolioConstants {
  /// ₹10,00,000 of starting cash.
  static const startingPortfolio = PortfolioEntity(
    cash: MoneyEntity(100000000),
  );

  static const maxOrderQuantity = 100000;
}
