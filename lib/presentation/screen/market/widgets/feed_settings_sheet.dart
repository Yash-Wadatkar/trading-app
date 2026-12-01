import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/resource/constant/feed_constants.dart';
import 'package:trading_app/domain/resource/constant/market_catalog.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/market/cubit/market_cubit.dart';
import 'package:trading_app/presentation/screen/shell/cubit/shell_cubit.dart';

class FeedSettingsSheet extends StatelessWidget {
  const FeedSettingsSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    builder: (_) => const FeedSettingsSheet(),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.lg),
        child: BlocBuilder<MarketCubit, MarketState>(
          buildWhen: (previous, current) {
            final configChanged = previous.config != current.config;
            final throughputChanged = previous.throughput != current.throughput;
            return configChanged || throughputChanged;
          },
          builder: (context, state) {
            final cubit = context.read<MarketCubit>();
            final config = state.config;
            final total =
                config.ticksPerSecondPerStock * MarketCatalog.stocks.length;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  StringManager.feedSettingsTitle,
                  style: StyleManager.headline,
                ),
                const SizedBox(height: Space.xs),
                Text(
                  StringManager.feedSettingsSubtitle,
                  style: StyleManager.caption.copyWith(
                    color: ColorManager.textSecondary,
                  ),
                ),
                const SizedBox(height: Space.xl),
                Row(
                  children: [
                    Text(
                      StringManager.tickRateLabel,
                      style: StyleManager.overline.copyWith(
                        color: ColorManager.textMuted,
                      ),
                    ),
                    const Spacer(),
                    if (config.isStressRate) _buildStressBadge(),
                  ],
                ),
                const SizedBox(height: Space.sm),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      for (final rate in FeedConstants.tickRateOptions)
                        ButtonSegment(value: rate, label: Text('$rate')),
                    ],
                    selected: {config.ticksPerSecondPerStock},
                    onSelectionChanged: (selection) =>
                        cubit.tickRateSelected(selection.first),
                  ),
                ),
                const SizedBox(height: Space.sm),
                Text(
                  StringManager.tickRateSummary(total, state.throughput),
                  style: StyleManager.priceSmall.copyWith(
                    color: ColorManager.textSecondary,
                  ),
                ),
                const SizedBox(height: Space.lg),
                const Divider(),
                BlocSelector<ShellCubit, ShellState, bool>(
                  selector: (state) => state.showPerformanceOverlay,
                  builder: (context, showOverlay) => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(StringManager.performanceOverlay),
                    subtitle: const Text(StringManager.performanceOverlayHint),
                    value: showOverlay,
                    onChanged: (_) =>
                        context.read<ShellCubit>().performanceOverlayToggled(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

Widget _buildStressBadge() {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: Space.sm,
      vertical: Space.xxs,
    ),
    decoration: BoxDecoration(
      color: ColorManager.loss.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: Text(
      StringManager.stressBadge,
      style: StyleManager.overline.copyWith(color: ColorManager.loss),
    ),
  );
}
