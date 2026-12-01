import 'package:trading_app/data/model/watchlist_model.dart';

abstract interface class WatchlistLocalSource {
  /// Null when nothing is saved yet or the saved data can't be read.
  List<WatchlistModel>? read();

  Future<void> write(List<WatchlistModel> watchlists);
}
