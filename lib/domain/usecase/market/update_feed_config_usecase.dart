import 'package:fpdart/fpdart.dart';
import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/domain/repository/market_repository.dart';
import 'package:trading_app/domain/entity/feed_config_entity.dart';

class UpdateFeedConfigUseCase
    implements UseCase<FeedConfigEntity, FeedConfigEntity> {
  UpdateFeedConfigUseCase(this._repository);

  final MarketRepository _repository;

  @override
  Future<Either<Failure, FeedConfigEntity>> call(
    FeedConfigEntity config,
  ) async {
    if (config.ticksPerSecondPerStock <= 0) {
      return left(
        const ValidationFailure('Tick rate must be at least 1 per second'),
      );
    }
    _repository.updateConfig(config);
    return right(_repository.config);
  }
}
