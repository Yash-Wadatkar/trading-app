import 'package:trading_app/data/model/instrument_model.dart';
import 'package:trading_app/domain/resource/constant/market_catalog.dart';

typedef _Pricing = ({int previousClosePaise, int openPaise, double volatility});

/// Starting prices for the stocks in [MarketCatalog]. The catalog decides
/// which stocks exist; this only supplies their prices. If a stock is in
/// the catalog but has no price here, the app stops at launch with a clear
/// error instead of showing an empty row.
///
/// Volatility is how jumpy a stock is. The values are chosen so a typical
/// big stock moves about 1–2% over a trading day, like real NSE stocks.
abstract final class InstrumentSeeds {
  static final List<InstrumentModel> all = List.unmodifiable([
    for (final stock in MarketCatalog.stocks) _seedFor(stock.symbol),
  ]);

  static InstrumentModel _seedFor(String symbol) {
    final pricing = _pricing[symbol];
    if (pricing == null) {
      throw StateError('No opening price seeded for listed stock $symbol');
    }
    return InstrumentModel(
      symbol: symbol,
      previousClosePaise: pricing.previousClosePaise,
      openPaise: pricing.openPaise,
      volatility: pricing.volatility,
    );
  }

  static const _pricing = <String, _Pricing>{
    'RELIANCE': (
      previousClosePaise: 142050,
      openPaise: 142310,
      volatility: 0.00012,
    ),
    'TCS': (previousClosePaise: 345000, openPaise: 344420, volatility: 0.00010),
    'INFY': (
      previousClosePaise: 158025,
      openPaise: 158540,
      volatility: 0.00013,
    ),
    'HDFCBANK': (
      previousClosePaise: 195480,
      openPaise: 195100,
      volatility: 0.00009,
    ),
    'ICICIBANK': (
      previousClosePaise: 138260,
      openPaise: 138900,
      volatility: 0.00011,
    ),
    'SBIN': (previousClosePaise: 82035, openPaise: 82210, volatility: 0.00015),
    'ITC': (previousClosePaise: 41040, openPaise: 41075, volatility: 0.00010),
    'LT': (previousClosePaise: 360590, openPaise: 361200, volatility: 0.00011),
    'BHARTIARTL': (
      previousClosePaise: 195030,
      openPaise: 194600,
      volatility: 0.00011,
    ),
    'AXISBANK': (
      previousClosePaise: 115060,
      openPaise: 115480,
      volatility: 0.00014,
    ),
  };
}
