import 'package:trading_app/data/model/instrument_model.dart';
import 'package:trading_app/domain/entity/money_entity.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';

extension InstrumentModelMapper on InstrumentModel {
  QuoteEntity toOpeningQuote(DateTime at) => QuoteEntity.opening(
    symbol: symbol,
    previousClose: MoneyEntity(previousClosePaise),
    open: MoneyEntity(openPaise),
    at: at,
  );
}
