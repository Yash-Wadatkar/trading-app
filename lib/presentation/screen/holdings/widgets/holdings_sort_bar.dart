import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/holdings/cubit/holdings_cubit.dart';

class HoldingsSortBar extends StatelessWidget {
  const HoldingsSortBar({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = context.select((HoldingsCubit cubit) => cubit.state.sort);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.xl,
        Space.lg,
        Space.sm,
      ),
      child: Row(
        children: [
          Text(
            StringManager.sortBy.toUpperCase(),
            style: StyleManager.overline.copyWith(
              color: ColorManager.textMuted,
            ),
          ),
          const SizedBox(width: Space.md),
          for (final sort in HoldingsSort.values) ...[
            _buildSortChip(context, sort: sort, selected: sort == selected),
            const SizedBox(width: Space.sm),
          ],
        ],
      ),
    );
  }
}

Widget _buildSortChip(
  BuildContext context, {
  required HoldingsSort sort,
  required bool selected,
}) {
  final label = switch (sort) {
    HoldingsSort.pnl => StringManager.sortPnl,
    HoldingsSort.value => StringManager.sortValue,
    HoldingsSort.symbol => StringManager.sortSymbol,
  };
  return Material(
    color: selected
        ? ColorManager.accent.withValues(alpha: 0.16)
        : Colors.transparent,
    shape: StadiumBorder(
      side: BorderSide(
        color: selected ? ColorManager.accent : ColorManager.outlineStrong,
      ),
    ),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: () => context.read<HoldingsCubit>().sortSelected(sort),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.xs + Space.xxs,
        ),
        child: Text(
          label,
          style: StyleManager.label.copyWith(
            color: selected ? ColorManager.accent : ColorManager.textSecondary,
          ),
        ),
      ),
    ),
  );
}
