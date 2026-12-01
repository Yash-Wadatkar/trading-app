import 'dart:math';

/// Picks each stock's next price: a small random move, with a gentle pull
/// back towards yesterday's close so it doesn't drift away forever.
///
/// Every price follows NSE rules: it moves in steps of 5 paise and stays
/// within 10% above or below yesterday's close.
class PriceSimulator {
  PriceSimulator({Random? random}) : _random = random ?? Random();

  static const tickSizePaise = 5;
  static const circuitLimit = 0.10;
  static const _reversionPerSecond = 0.0005;

  final Random _random;

  int nextPrice({
    required int currentPaise,
    required int referencePaise,
    required double volatility,
    required int ticksPerSecond,
  }) {
    final rate = max(1, ticksPerSecond);
    final deviation = (currentPaise - referencePaise) / referencePaise;
    final drift = -_reversionPerSecond * deviation / rate;
    final shock = volatility / sqrt(rate) * _gaussian();
    final proposed = currentPaise * (1 + drift + shock);

    final lower = _snapUp(referencePaise * (1 - circuitLimit));
    final upper = _snapDown(referencePaise * (1 + circuitLimit));
    return _snapNearest(proposed).clamp(lower, upper);
  }

  int _snapNearest(double paise) =>
      max(tickSizePaise, (paise / tickSizePaise).round() * tickSizePaise);

  int _snapUp(double paise) =>
      max(tickSizePaise, (paise / tickSizePaise).ceil() * tickSizePaise);

  int _snapDown(double paise) =>
      (paise / tickSizePaise).floor() * tickSizePaise;

  double _gaussian() {
    final u1 = 1 - _random.nextDouble();
    final u2 = _random.nextDouble();
    return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
  }
}
