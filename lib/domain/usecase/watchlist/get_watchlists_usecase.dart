import 'package:fpdart/fpdart.dart';
import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/domain/repository/watchlist_repository.dart';
import 'package:trading_app/domain/entity/watchlist_entity.dart';

class GetWatchlistsUseCase implements UseCase<List<WatchlistEntity>, NoParams> {
  GetWatchlistsUseCase(this._repository);

  final WatchlistRepository _repository;

  @override
  Future<Either<Failure, List<WatchlistEntity>>> call(NoParams params) =>
      _repository.fetchWatchlists();
}
