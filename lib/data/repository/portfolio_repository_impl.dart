import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:trading_app/common/error/exceptions.dart';
import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/common/utils/stream_utils.dart';
import 'package:trading_app/data/mapping/portfolio_mapper.dart';
import 'package:trading_app/data/source/def/portfolio_local_source.dart';
import 'package:trading_app/domain/repository/portfolio_repository.dart';
import 'package:trading_app/domain/resource/constant/portfolio_constants.dart';
import 'package:trading_app/domain/entity/portfolio_entity.dart';

class PortfolioRepositoryImpl implements PortfolioRepository {
  PortfolioRepositoryImpl(this._localSource)
    : _portfolio =
          _localSource.read()?.toEntity() ??
          PortfolioConstants.startingPortfolio;

  final PortfolioLocalSource _localSource;
  final _changes = StreamController<PortfolioEntity>.broadcast();
  PortfolioEntity _portfolio;

  @override
  PortfolioEntity get portfolio => _portfolio;

  @override
  Stream<PortfolioEntity> watchPortfolio() =>
      currentThenUpdates(() => _portfolio, _changes.stream);

  @override
  Future<Either<Failure, Unit>> savePortfolio(PortfolioEntity portfolio) async {
    try {
      await _localSource.write(portfolio.toModel());
    } on StorageException catch (error) {
      return left(StorageFailure(error.message));
    } catch (_) {
      return left(const StorageFailure());
    }
    _portfolio = portfolio;
    _changes.add(portfolio);
    return right(unit);
  }
}
