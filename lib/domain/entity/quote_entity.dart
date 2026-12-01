import 'package:equatable/equatable.dart';
import 'package:trading_app/domain/entity/money_entity.dart';

enum PriceMove { up, down, flat }

class QuoteEntity extends Equatable {
  const QuoteEntity({
    required this.symbol,
    required this.ltp,
    required this.previousLtp,
    required this.previousClose,
    required this.sequence,
    required this.updatedAt,
  });

  factory QuoteEntity.opening({
    required String symbol,
    required MoneyEntity previousClose,
    required MoneyEntity open,
    required DateTime at,
  }) => QuoteEntity(
    symbol: symbol,
    ltp: open,
    previousLtp: open,
    previousClose: previousClose,
    sequence: 0,
    updatedAt: at,
  );

  final String symbol;
  final MoneyEntity ltp;

  /// The price shown on screen before [ltp]. Comparing the two decides
  /// whether the price flashes green (up) or red (down).
  final MoneyEntity previousLtp;
  final MoneyEntity previousClose;

  /// Goes up by one every time a new price for this stock reaches the
  /// screen.
  final int sequence;
  final DateTime updatedAt;

  MoneyEntity get change => ltp - previousClose;

  int get changeBasisPoints => change.basisPointsOf(previousClose);

  PriceMove get move => ltp > previousLtp
      ? PriceMove.up
      : ltp < previousLtp
      ? PriceMove.down
      : PriceMove.flat;

  QuoteEntity traded(MoneyEntity price) => _copyWith(ltp: price);

  QuoteEntity publishedAfter(QuoteEntity shown, DateTime at) => _copyWith(
    previousLtp: shown.ltp,
    sequence: shown.sequence + 1,
    updatedAt: at,
  );

  QuoteEntity _copyWith({
    MoneyEntity? ltp,
    MoneyEntity? previousLtp,
    int? sequence,
    DateTime? updatedAt,
  }) => QuoteEntity(
    symbol: symbol,
    ltp: ltp ?? this.ltp,
    previousLtp: previousLtp ?? this.previousLtp,
    previousClose: previousClose,
    sequence: sequence ?? this.sequence,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object> get props => [symbol, ltp, previousLtp, previousClose, sequence];
}
