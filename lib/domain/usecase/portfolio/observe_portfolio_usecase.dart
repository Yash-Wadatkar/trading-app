import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/domain/repository/portfolio_repository.dart';
import 'package:trading_app/domain/entity/portfolio_entity.dart';

class ObservePortfolioUseCase
    implements StreamUseCase<PortfolioEntity, NoParams> {
  ObservePortfolioUseCase(this._repository);

  final PortfolioRepository _repository;

  @override
  Stream<PortfolioEntity> call(NoParams params) => _repository.watchPortfolio();
}
