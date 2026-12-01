import 'package:fpdart/fpdart.dart';
import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/domain/repository/market_repository.dart';

class StartMarketFeedUseCase implements UseCase<Unit, NoParams> {
  StartMarketFeedUseCase(this._repository);

  final MarketRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    try {
      _repository.start();
      return right(unit);
    } catch (error) {
      return left(UnexpectedFailure(error.toString()));
    }
  }
}
