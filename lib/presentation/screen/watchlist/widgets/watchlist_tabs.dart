import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/watchlist_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/watchlist/cubit/watchlists_cubit.dart';
import 'package:trading_app/presentation/screen/watchlist/watchlist_actions.dart';

class WatchlistTabs extends StatelessWidget {
  const WatchlistTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      WatchlistsCubit,
      WatchlistsState,
      (List<WatchlistEntity>, String?)
    >(
      selector: (state) => (state.watchlists, state.selectedId),
      builder: (context, value) {
        final (watchlists, selectedId) = value;
        return SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            itemCount: watchlists.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: Space.sm),
            itemBuilder: (context, index) {
              if (index == watchlists.length) {
                return _buildTabChip(
                  label: StringManager.newList,
                  icon: Icons.add_rounded,
                  onTap: () => WatchlistActions.create(context),
                );
              }
              final watchlist = watchlists[index];
              return _buildTabChip(
                label: watchlist.name,
                count: watchlist.length,
                selected: watchlist.id == selectedId,
                onTap: () => context.read<WatchlistsCubit>().watchlistSelected(
                  watchlist.id,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

Widget _buildTabChip({
  required String label,
  required VoidCallback onTap,
  int? count,
  IconData? icon,
  bool selected = false,
}) {
  final foreground = selected
      ? ColorManager.background
      : ColorManager.textSecondary;
  return AnimatedContainer(
    duration: Motion.fast,
    decoration: BoxDecoration(
      color: selected ? ColorManager.textPrimary : Colors.transparent,
      borderRadius: BorderRadius.circular(Radii.pill),
      border: Border.all(
        color: selected ? ColorManager.textPrimary : ColorManager.outlineStrong,
      ),
    ),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.md + 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: Space.xs),
              ],
              Text(
                label,
                style: StyleManager.label.copyWith(
                  color: foreground,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: Space.sm),
                Text(
                  '$count',
                  style: StyleManager.priceSmall.copyWith(
                    color: foreground.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
