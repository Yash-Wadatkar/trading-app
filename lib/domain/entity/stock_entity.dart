import 'package:equatable/equatable.dart';

class StockEntity extends Equatable {
  const StockEntity({
    required this.symbol,
    required this.name,
    required this.sector,
  });

  final String symbol;
  final String name;
  final String sector;

  @override
  List<Object> get props => [symbol, name, sector];
}
