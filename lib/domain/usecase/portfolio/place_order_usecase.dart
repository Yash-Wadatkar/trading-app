import 'package:fpdart/fpdart.dart';
import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/common/utils/id_generator.dart';
import 'package:trading_app/domain/repository/market_repository.dart';
import 'package:trading_app/domain/repository/portfolio_repository.dart';
import 'package:trading_app/domain/resource/constant/portfolio_constants.dart';
import 'package:trading_app/domain/resource/input/order_request.dart';
import 'package:trading_app/domain/entity/order_entity.dart';
import 'package:trading_app/domain/entity/order_receipt_entity.dart';
import 'package:trading_app/domain/service/order_validator.dart';

/// Places the order at the very latest price at the moment you submit, and
/// checks your cash and shares again at that price before saving it.
class PlaceOrderUseCase implements UseCase<OrderReceiptEntity, OrderRequest> {
  PlaceOrderUseCase(this._marketRepository, this._portfolioRepository);

  final MarketRepository _marketRepository;
  final PortfolioRepository _portfolioRepository;

  @override
  Future<Either<Failure, OrderReceiptEntity>> call(OrderRequest request) async {
    final quantity = request.quantity;
    if (quantity <= 0 || quantity > PortfolioConstants.maxOrderQuantity) {
      return left(const ValidationFailure('Enter a valid whole quantity'));
    }

    final quote = _marketRepository.latestQuote(request.symbol);
    if (quote == null) return left(const PriceUnavailableFailure());

    final portfolio = _portfolioRepository.portfolio;
    final issue = OrderValidator.check(
      side: request.side,
      quantity: quantity,
      price: quote.ltp,
      cash: portfolio.cash,
      heldQuantity: portfolio.heldQuantity(request.symbol),
    );
    if (issue != null) {
      return left(switch (issue) {
        OrderIssue.insufficientFunds => const InsufficientFundsFailure(),
        OrderIssue.insufficientHoldings => const InsufficientHoldingsFailure(),
      });
    }

    final order = OrderEntity(
      id: IdGenerator.next(),
      symbol: request.symbol,
      side: request.side,
      quantity: quantity,
      price: quote.ltp,
      placedAt: DateTime.now(),
    );
    final updated = portfolio.withExecuted(order);
    final saved = await _portfolioRepository.savePortfolio(updated);
    return saved.map(
      (_) => OrderReceiptEntity(
        order: order,
        cashAfter: updated.cash,
        holdingAfter: updated.holdings[request.symbol],
      ),
    );
  }
}
