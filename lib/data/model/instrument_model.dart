class InstrumentModel {
  const InstrumentModel({
    required this.symbol,
    required this.previousClosePaise,
    required this.openPaise,
    required this.volatility,
  });

  final String symbol;
  final int previousClosePaise;
  final int openPaise;

  /// How jumpy the price is: the typical size of a one-second move, as a
  /// fraction (0.0001 means about 0.01%).
  final double volatility;
}
