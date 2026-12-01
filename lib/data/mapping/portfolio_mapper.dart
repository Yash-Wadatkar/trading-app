import 'package:trading_app/data/model/portfolio_model.dart';
import 'package:trading_app/domain/resource/constant/market_catalog.dart';
import 'package:trading_app/domain/entity/holding_entity.dart';
import 'package:trading_app/domain/entity/money_entity.dart';
import 'package:trading_app/domain/entity/order_entity.dart';
import 'package:trading_app/domain/entity/portfolio_entity.dart';

extension PortfolioModelMapper on PortfolioModel {
  PortfolioEntity toEntity() => PortfolioEntity(
    cash: MoneyEntity(cashPaise),
    holdings: Map.unmodifiable({
      for (final holding in holdings.map((model) => model.toEntity()).nonNulls)
        holding.symbol: holding,
    }),
    orders: List.unmodifiable(orders.map((model) => model.toEntity()).nonNulls),
  );
}

extension HoldingModelMapper on HoldingModel {
  HoldingEntity? toEntity() {
    if (!MarketCatalog.isListed(symbol) || quantity <= 0) return null;
    return HoldingEntity(
      symbol: symbol,
      quantity: quantity,
      invested: MoneyEntity(investedPaise),
    );
  }
}

extension OrderModelMapper on OrderModel {
  OrderEntity? toEntity() {
    final orderSide = OrderSide.values.asNameMap()[side];
    if (orderSide == null || quantity <= 0) return null;
    return OrderEntity(
      id: id,
      symbol: symbol,
      side: orderSide,
      quantity: quantity,
      price: MoneyEntity(pricePaise),
      placedAt: DateTime.fromMillisecondsSinceEpoch(placedAtMillis),
    );
  }
}

extension PortfolioMapper on PortfolioEntity {
  PortfolioModel toModel() => PortfolioModel(
    cashPaise: cash.paise,
    holdings: [
      for (final holding in holdings.values)
        HoldingModel(
          symbol: holding.symbol,
          quantity: holding.quantity,
          investedPaise: holding.invested.paise,
        ),
    ],
    orders: [
      for (final order in orders)
        OrderModel(
          id: order.id,
          symbol: order.symbol,
          side: order.side.name,
          quantity: order.quantity,
          pricePaise: order.price.paise,
          placedAtMillis: order.placedAt.millisecondsSinceEpoch,
        ),
    ],
  );
}
