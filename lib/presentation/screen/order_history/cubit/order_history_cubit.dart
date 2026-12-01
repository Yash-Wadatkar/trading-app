import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/domain/entity/order_entity.dart';
import 'package:trading_app/domain/entity/portfolio_entity.dart';
import 'package:trading_app/domain/usecase/portfolio/observe_portfolio_usecase.dart';

class OrderHistoryCubit extends Cubit<List<OrderEntity>> {
  OrderHistoryCubit(this._observePortfolio) : super(const []);

  final ObservePortfolioUseCase _observePortfolio;
  StreamSubscription<PortfolioEntity>? _subscription;

  void start() {
    _subscription ??= _observePortfolio(
      const NoParams(),
    ).listen((portfolio) => emit(portfolio.orders));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
