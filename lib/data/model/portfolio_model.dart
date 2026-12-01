class PortfolioModel {
  const PortfolioModel({
    required this.cashPaise,
    required this.holdings,
    required this.orders,
  });

  final int cashPaise;
  final List<HoldingModel> holdings;
  final List<OrderModel> orders;

  static PortfolioModel? tryParse(Object? json) {
    if (json is! Map) return null;
    final cash = json['cashPaise'];
    final holdings = json['holdings'];
    final orders = json['orders'];
    if (cash is! int || holdings is! List || orders is! List) return null;
    return PortfolioModel(
      cashPaise: cash,
      holdings: holdings.map(HoldingModel.tryParse).nonNulls.toList(),
      orders: orders.map(OrderModel.tryParse).nonNulls.toList(),
    );
  }

  Map<String, Object> toJson() => {
    'cashPaise': cashPaise,
    'holdings': [for (final holding in holdings) holding.toJson()],
    'orders': [for (final order in orders) order.toJson()],
  };
}

class HoldingModel {
  const HoldingModel({
    required this.symbol,
    required this.quantity,
    required this.investedPaise,
  });

  final String symbol;
  final int quantity;
  final int investedPaise;

  static HoldingModel? tryParse(Object? json) {
    if (json is! Map) return null;
    final symbol = json['symbol'];
    final quantity = json['quantity'];
    final invested = json['investedPaise'];
    if (symbol is! String || quantity is! int || invested is! int) return null;
    return HoldingModel(
      symbol: symbol,
      quantity: quantity,
      investedPaise: invested,
    );
  }

  Map<String, Object> toJson() => {
    'symbol': symbol,
    'quantity': quantity,
    'investedPaise': investedPaise,
  };
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.pricePaise,
    required this.placedAtMillis,
  });

  final String id;
  final String symbol;
  final String side;
  final int quantity;
  final int pricePaise;
  final int placedAtMillis;

  static OrderModel? tryParse(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final symbol = json['symbol'];
    final side = json['side'];
    final quantity = json['quantity'];
    final price = json['pricePaise'];
    final placedAt = json['placedAtMillis'];
    if (id is! String ||
        symbol is! String ||
        side is! String ||
        quantity is! int ||
        price is! int ||
        placedAt is! int) {
      return null;
    }
    return OrderModel(
      id: id,
      symbol: symbol,
      side: side,
      quantity: quantity,
      pricePaise: price,
      placedAtMillis: placedAt,
    );
  }

  Map<String, Object> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side,
    'quantity': quantity,
    'pricePaise': pricePaise,
    'placedAtMillis': placedAtMillis,
  };
}
