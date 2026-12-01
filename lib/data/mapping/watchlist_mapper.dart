import 'package:trading_app/data/model/watchlist_model.dart';
import 'package:trading_app/domain/resource/constant/market_catalog.dart';
import 'package:trading_app/domain/entity/watchlist_entity.dart';
import 'package:trading_app/domain/service/watchlist_name_policy.dart';

extension WatchlistModelMapper on WatchlistModel {
  /// Skips unknown or repeated stocks, so old or damaged saved data can't
  /// break the screen.
  WatchlistEntity? toEntity() {
    final cleanName = WatchlistNamePolicy.normalize(name);
    if (id.isEmpty || cleanName.isEmpty) return null;
    final seen = <String>{};
    final validSymbols = symbols.where((symbol) {
      final isListed = MarketCatalog.isListed(symbol);
      return isListed && seen.add(symbol);
    }).toList();
    return WatchlistEntity(
      id: id,
      name: cleanName,
      symbols: List.unmodifiable(validSymbols),
    );
  }
}

extension WatchlistMapper on WatchlistEntity {
  WatchlistModel toModel() =>
      WatchlistModel(id: id, name: name, symbols: symbols);
}
