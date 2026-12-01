import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/domain/repository/market_repository.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';

class ObserveQuotesUseCase
    implements StreamUseCase<Map<String, QuoteEntity>, NoParams> {
  ObserveQuotesUseCase(this._repository);

  final MarketRepository _repository;

  @override
  Stream<Map<String, QuoteEntity>> call(NoParams params) =>
      _repository.watchQuotes();
}
