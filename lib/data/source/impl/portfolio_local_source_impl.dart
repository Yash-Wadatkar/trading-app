import 'dart:convert';

import 'package:trading_app/common/preference/preference_manager.dart';
import 'package:trading_app/data/model/portfolio_model.dart';
import 'package:trading_app/data/source/def/portfolio_local_source.dart';

class PortfolioLocalSourceImpl implements PortfolioLocalSource {
  PortfolioLocalSourceImpl(this._preferences);

  final PreferenceManager _preferences;

  @override
  PortfolioModel? read() {
    final raw = _preferences.getPortfolio();
    if (raw == null) return null;
    try {
      return PortfolioModel.tryParse(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(PortfolioModel portfolio) =>
      _preferences.setPortfolio(jsonEncode(portfolio.toJson()));
}
