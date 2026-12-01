import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/money_entity.dart';

abstract final class ColorManager {
  static const background = Color(0xFF0B0C0A);
  static const surface = Color(0xFF131511);
  static const surfaceRaised = Color(0xFF1C1F19);
  static const outline = Color(0x14FFFFFF);
  static const outlineStrong = Color(0x2EFFFFFF);

  static const textPrimary = Color(0xFFECE8DD);
  static const textSecondary = Color(0xFFA3A598);
  static const textMuted = Color(0xFF6D7166);

  static const accent = Color(0xFFD6A24E);
  static const onAccent = Color(0xFF17130A);

  static const gain = Color(0xFF5CCB91);
  static const loss = Color(0xFFF06A5B);

  static Color forChange(MoneyEntity change) => change.isPositive
      ? gain
      : change.isNegative
      ? loss
      : textSecondary;
}
