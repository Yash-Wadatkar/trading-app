import 'package:intl/intl.dart';
import 'package:trading_app/domain/entity/money_entity.dart';

abstract final class Formatters {
  static final _indianGrouping = NumberFormat('#,##,##0', 'en_IN');
  static final _timestamp = DateFormat('d MMM yyyy, HH:mm:ss');

  static String quantity(int shares) => _indianGrouping.format(shares);

  static String timestamp(DateTime time) => _timestamp.format(time);

  /// Builds the text from whole rupees and paise, so a rounding error like
  /// ₹10.299999 can never show up.
  static String money(
    MoneyEntity value, {
    bool withSymbol = true,
    bool withPlus = false,
  }) {
    final sign = value.isNegative
        ? '-'
        : withPlus && value.isPositive
        ? '+'
        : '';
    final symbol = withSymbol ? '₹' : '';
    final rupees = _indianGrouping.format(value.wholeRupees);
    final paise = value.remainderPaise.toString().padLeft(2, '0');
    return '$sign$symbol$rupees.$paise';
  }

  static String percent(int basisPoints, {bool withPlus = true}) {
    final sign = basisPoints < 0
        ? '-'
        : withPlus && basisPoints > 0
        ? '+'
        : '';
    final magnitude = basisPoints.abs();
    final fraction = (magnitude % 100).toString().padLeft(2, '0');
    return '$sign${magnitude ~/ 100}.$fraction%';
  }
}
