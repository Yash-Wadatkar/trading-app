import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';

/// Shows the price with a soft green or red tint each time it moves.
///
/// The colour fades in, stays for a moment and fades out. A new flash
/// starts only when a new price arrives. If you scroll a row back into view
/// or come back to a screen, it picks up wherever the flash should be by
/// now, so an old price change never flashes again.
class PriceFlash extends StatelessWidget {
  const PriceFlash({
    super.key,
    required this.quote,
    required this.text,
    required this.style,
    this.padding = const EdgeInsets.symmetric(
      horizontal: Space.xs + Space.xxs,
      vertical: Space.xxs,
    ),
  });

  static const _rise = 0.18;
  static const _washOpacity = 0.12;

  final QuoteEntity quote;
  final String text;
  final TextStyle style;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final baseColor = style.color ?? ColorManager.textPrimary;
    final tint = switch (quote.move) {
      PriceMove.up => ColorManager.gain,
      PriceMove.down => ColorManager.loss,
      PriceMove.flat => baseColor,
    };
    final remaining = Motion.flash - DateTime.now().difference(quote.updatedAt);
    final hasFlash = quote.move != PriceMove.flat && remaining > Duration.zero;
    final startProgress = hasFlash
        ? 1 - remaining.inMicroseconds / Motion.flash.inMicroseconds
        : 1.0;

    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        key: ValueKey(quote.sequence),
        tween: Tween(begin: startProgress, end: 1),
        duration: hasFlash ? remaining : Motion.flash,
        builder: (context, progress, _) {
          final intensity = _intensity(progress);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: tint.withValues(alpha: _washOpacity * intensity),
              borderRadius: BorderRadius.circular(Radii.xs),
            ),
            child: Padding(
              padding: padding,
              child: Text(
                text,
                maxLines: 1,
                style: style.copyWith(
                  color: Color.lerp(baseColor, tint, intensity),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static double _intensity(double progress) => progress < _rise
      ? Curves.easeOut.transform(progress / _rise)
      : 1 - Curves.easeInOut.transform((progress - _rise) / (1 - _rise));
}
