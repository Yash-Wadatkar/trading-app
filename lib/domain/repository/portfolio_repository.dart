import 'package:fpdart/fpdart.dart';
import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/domain/entity/portfolio_entity.dart';

abstract interface class PortfolioRepository {
  PortfolioEntity get portfolio;

  /// Sends the current portfolio straight away, then every saved change.
  Stream<PortfolioEntity> watchPortfolio();

  /// Saves to the device first and only then updates the app, so the
  /// screen never shows something that wasn't actually saved.
  Future<Either<Failure, Unit>> savePortfolio(PortfolioEntity portfolio);
}
