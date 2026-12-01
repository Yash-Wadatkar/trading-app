import 'package:equatable/equatable.dart';

/// An amount of money, stored as a whole number of paise (₹1 = 100 paise).
/// Whole numbers add up exactly, so totals never end up a paisa off.
class MoneyEntity extends Equatable implements Comparable<MoneyEntity> {
  const MoneyEntity(this.paise);

  const MoneyEntity.zero() : paise = 0;

  static const paisePerRupee = 100;
  static const _basisPointsPerUnit = 10000;

  final int paise;

  int get wholeRupees => paise.abs() ~/ paisePerRupee;
  int get remainderPaise => paise.abs() % paisePerRupee;

  bool get isZero => paise == 0;
  bool get isNegative => paise < 0;
  bool get isPositive => paise > 0;

  MoneyEntity operator +(MoneyEntity other) => MoneyEntity(paise + other.paise);
  MoneyEntity operator -(MoneyEntity other) => MoneyEntity(paise - other.paise);

  bool operator >(MoneyEntity other) => paise > other.paise;
  bool operator <(MoneyEntity other) => paise < other.paise;

  MoneyEntity times(int quantity) => MoneyEntity(paise * quantity);

  /// This amount × [numerator] ÷ [denominator], rounded to the nearest paisa.
  MoneyEntity scaled(int numerator, int denominator) {
    if (denominator == 0) return const MoneyEntity.zero();
    return MoneyEntity(_divideRounded(paise * numerator, denominator));
  }

  MoneyEntity dividedBy(int divisor) => scaled(1, divisor);

  /// This amount as a percentage of [base], times 100 so it stays a whole
  /// number: 1.25% comes back as 125. Rounded to the nearest value.
  int basisPointsOf(MoneyEntity base) {
    if (base.isZero) return 0;
    return _divideRounded(paise * _basisPointsPerUnit, base.paise);
  }

  static int _divideRounded(int numerator, int denominator) {
    final negative = (numerator < 0) != (denominator < 0);
    final n = numerator.abs();
    final d = denominator.abs();
    final quotient = (2 * n + d) ~/ (2 * d);
    return negative ? -quotient : quotient;
  }

  @override
  int compareTo(MoneyEntity other) => paise.compareTo(other.paise);

  @override
  List<Object> get props => [paise];

  @override
  String toString() => 'Money($paise)';
}
