import 'package:fpdart/fpdart.dart';
import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/domain/entity/watchlist_entity.dart';

abstract interface class WatchlistRepository {
  /// Empty until the user creates their first list.
  Future<Either<Failure, List<WatchlistEntity>>> fetchWatchlists();

  Future<Either<Failure, Unit>> saveWatchlists(
    List<WatchlistEntity> watchlists,
  );
}
