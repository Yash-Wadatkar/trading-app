import 'package:material_ui/material_ui.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';

abstract final class StyleManager {
  static const sansFamily = 'IBMPlexSans';
  static const _monoFamily = 'IBMPlexMono';

  static final display = _sans(28, FontWeight.w600, letterSpacing: -0.8);
  static final headline = _sans(19, FontWeight.w600, letterSpacing: -0.3);
  static final title = _sans(15, FontWeight.w600);
  static final body = _sans(14, FontWeight.w400, height: 1.45);
  static final label = _sans(13, FontWeight.w500);
  static final caption = _sans(12, FontWeight.w400);
  static final overline = _sans(10.5, FontWeight.w600, letterSpacing: 1.6);

  static final priceHero = _mono(36, letterSpacing: -1.2);
  static final price = _mono(15);
  static final priceSmall = _mono(11.5, weight: FontWeight.w400);

  static TextStyle _sans(
    double size,
    FontWeight weight, {
    double height = 1.3,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: sansFamily,
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: letterSpacing,
    color: ColorManager.textPrimary,
  );

  /// Every digit gets the same width, so prices don't shift left and right
  /// as they change.
  static TextStyle _mono(
    double size, {
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: _monoFamily,
    fontSize: size,
    fontWeight: weight,
    height: 1.25,
    letterSpacing: letterSpacing,
    color: ColorManager.textPrimary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
