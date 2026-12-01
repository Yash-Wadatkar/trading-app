import 'package:trading_app/domain/entity/stock_entity.dart';

abstract final class MarketCatalog {
  static const stocks = <StockEntity>[
    StockEntity(
      symbol: 'RELIANCE',
      name: 'Reliance Industries',
      sector: 'Energy',
    ),
    StockEntity(symbol: 'TCS', name: 'Tata Consultancy Services', sector: 'IT'),
    StockEntity(symbol: 'INFY', name: 'Infosys', sector: 'IT'),
    StockEntity(symbol: 'HDFCBANK', name: 'HDFC Bank', sector: 'Banking'),
    StockEntity(symbol: 'ICICIBANK', name: 'ICICI Bank', sector: 'Banking'),
    StockEntity(symbol: 'SBIN', name: 'State Bank of India', sector: 'Banking'),
    StockEntity(symbol: 'ITC', name: 'ITC', sector: 'FMCG'),
    StockEntity(
      symbol: 'LT',
      name: 'Larsen & Toubro',
      sector: 'Infrastructure',
    ),
    StockEntity(symbol: 'BHARTIARTL', name: 'Bharti Airtel', sector: 'Telecom'),
    StockEntity(symbol: 'AXISBANK', name: 'Axis Bank', sector: 'Banking'),
  ];

  static final Map<String, StockEntity> _bySymbol = {
    for (final stock in stocks) stock.symbol: stock,
  };

  static StockEntity? bySymbol(String symbol) => _bySymbol[symbol];

  static bool isListed(String symbol) => _bySymbol.containsKey(symbol);
}
