import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/market/cubit/market_cubit.dart';
import 'package:trading_app/presentation/screen/market/widgets/feed_settings_sheet.dart';
import 'package:trading_app/presentation/ui/live_dot.dart';

class MarketHeader extends StatelessWidget {
  const MarketHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.xl,
        Space.lg,
        Space.lg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  StringManager.marketOverline,
                  style: StyleManager.overline.copyWith(
                    color: ColorManager.accent,
                  ),
                ),
                const SizedBox(height: Space.xs + Space.xxs),
                Text(StringManager.marketTitle, style: StyleManager.display),
              ],
            ),
          ),
          _buildFeedStatusChip(),
        ],
      ),
    );
  }
}

Widget _buildFeedStatusChip() {
  return BlocSelector<MarketCubit, MarketState, (MarketStatus, int)>(
    selector: (state) => (state.status, state.throughput),
    builder: (context, value) {
      final (status, throughput) = value;
      final (label, color) = switch (status) {
        MarketStatus.live => (StringManager.statusLive, ColorManager.gain),
        MarketStatus.connecting => (
          StringManager.statusConnecting,
          ColorManager.textMuted,
        ),
        MarketStatus.failure => (StringManager.statusFailed, ColorManager.loss),
      };
      return Material(
        color: ColorManager.surface,
        shape: const StadiumBorder(
          side: BorderSide(color: ColorManager.outlineStrong),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => FeedSettingsSheet.show(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.xs,
              Space.xs,
              Space.md,
              Space.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                LiveDot(active: status == MarketStatus.live, color: color),
                Text(
                  label,
                  style: StyleManager.overline.copyWith(color: color),
                ),
                const SizedBox(width: Space.sm),
                Text(
                  StringManager.perSecond(throughput),
                  style: StyleManager.priceSmall.copyWith(
                    color: ColorManager.textSecondary,
                  ),
                ),
                const SizedBox(width: Space.sm),
                const Icon(
                  Icons.tune_rounded,
                  size: 16,
                  color: ColorManager.textMuted,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
