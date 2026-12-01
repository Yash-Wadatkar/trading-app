import 'package:fpdart/fpdart.dart';
import 'package:trading_app/common/error/exceptions.dart';
import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/data/mapping/watchlist_mapper.dart';
import 'package:trading_app/data/source/def/watchlist_local_source.dart';
import 'package:trading_app/domain/repository/watchlist_repository.dart';
import 'package:trading_app/domain/entity/watchlist_entity.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl(this._localSource);

  final WatchlistLocalSource _localSource;

  @override
  Future<Either<Failure, List<WatchlistEntity>>> fetchWatchlists() async {
    final models = _localSource.read() ?? const [];
    final seenIds = <String>{};
    final watchlists = models
        .map((model) => model.toEntity())
        .nonNulls
        .where((watchlist) => seenIds.add(watchlist.id))
        .toList();
    return right(watchlists);
  }

  @override
  Future<Either<Failure, Unit>> saveWatchlists(
    List<WatchlistEntity> watchlists,
  ) async {
    try {
      await _localSource.write([
        for (final watchlist in watchlists) watchlist.toModel(),
      ]);
      return right(unit);
    } on StorageException catch (error) {
      return left(StorageFailure(error.message));
    } catch (_) {
      return left(const StorageFailure());
    }
  }
}
