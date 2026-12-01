import 'package:trading_app/data/model/portfolio_model.dart';

abstract interface class PortfolioLocalSource {
  /// Null when nothing is saved yet or the saved data can't be read.
  PortfolioModel? read();

  Future<void> write(PortfolioModel portfolio);
}
