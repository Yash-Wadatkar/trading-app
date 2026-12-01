import 'package:fpdart/fpdart.dart';
import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/domain/repository/watchlist_repository.dart';
import 'package:trading_app/domain/entity/watchlist_entity.dart';

class SaveWatchlistsUseCase implements UseCase<Unit, List<WatchlistEntity>> {
  SaveWatchlistsUseCase(this._repository);

  final WatchlistRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(List<WatchlistEntity> watchlists) =>
      _repository.saveWatchlists(watchlists);
}
