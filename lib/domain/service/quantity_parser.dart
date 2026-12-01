import 'package:fpdart/fpdart.dart';
import 'package:trading_app/domain/resource/constant/portfolio_constants.dart';

enum QuantityIssue { empty, notANumber, fractional, notPositive, tooLarge }

/// Turns raw text into a whole, positive share count, or says why it can't.
abstract final class QuantityParser {
  static final _wholeNumber = RegExp(r'^[+-]?\d+$');
  static final _decimalNumber = RegExp(r'^[+-]?(\d+\.\d*|\.\d+)$');

  static Either<QuantityIssue, int> parse(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return left(QuantityIssue.empty);
    if (text.startsWith('-')) return left(QuantityIssue.notPositive);
    if (_decimalNumber.hasMatch(text)) return left(QuantityIssue.fractional);
    if (!_wholeNumber.hasMatch(text)) return left(QuantityIssue.notANumber);

    final value = int.tryParse(text);
    if (value == null || value > PortfolioConstants.maxOrderQuantity) {
      return left(QuantityIssue.tooLarge);
    }
    if (value <= 0) return left(QuantityIssue.notPositive);
    return right(value);
  }
}
