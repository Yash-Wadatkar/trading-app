import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/domain/repository/market_repository.dart';

class ObserveFeedThroughputUseCase implements StreamUseCase<int, NoParams> {
  ObserveFeedThroughputUseCase(this._repository);

  final MarketRepository _repository;

  @override
  Stream<int> call(NoParams params) => _repository.watchThroughput();
}
