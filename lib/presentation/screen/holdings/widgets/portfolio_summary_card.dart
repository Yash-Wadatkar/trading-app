import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/money_entity.dart';
import 'package:trading_app/domain/entity/portfolio_summary_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/holdings/cubit/holdings_cubit.dart';
import 'package:trading_app/presentation/utils/formatters.dart';

class PortfolioSummaryCard extends StatelessWidget {
  const PortfolioSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      HoldingsCubit,
      HoldingsState,
      (PortfolioSummaryEntity, MoneyEntity)
    >(
      selector: (state) => (state.summary, state.cash),
      builder: (context, value) {
        final (summary, cash) = value;
        final pnlColor = ColorManager.forChange(summary.pnl);
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: Space.lg),
          padding: const EdgeInsets.all(Space.lg),
          decoration: BoxDecoration(
            color: ColorManager.surface,
            borderRadius: BorderRadius.circular(Radii.lg),
            border: Border.all(color: ColorManager.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                StringManager.currentValue.toUpperCase(),
                style: StyleManager.overline.copyWith(
                  color: ColorManager.textMuted,
                ),
              ),
              const SizedBox(height: Space.xs),
              Text(
                Formatters.money(summary.currentValue),
                style: StyleManager.priceHero.copyWith(fontSize: 30),
              ),
              const SizedBox(height: Space.xs),
              Text(
                '${Formatters.money(summary.pnl, withPlus: true)}  '
                '(${Formatters.percent(summary.pnlBasisPoints)})',
                style: StyleManager.price.copyWith(color: pnlColor),
              ),
              const SizedBox(height: Space.lg),
              const Divider(),
              const SizedBox(height: Space.md),
              Row(
                children: [
                  _buildMetric(
                    label: StringManager.invested,
                    value: Formatters.money(summary.invested),
                  ),
                  _buildMetric(
                    label: StringManager.totalPnl,
                    value: Formatters.money(summary.pnl, withPlus: true),
                    color: pnlColor,
                  ),
                  _buildMetric(
                    label: StringManager.cash,
                    value: Formatters.money(cash),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

Widget _buildMetric({
  required String label,
  required String value,
  Color? color,
}) {
  return Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: StyleManager.caption.copyWith(color: ColorManager.textMuted),
        ),
        const SizedBox(height: Space.xxs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: StyleManager.priceSmall.copyWith(fontSize: 13, color: color),
          ),
        ),
      ],
    ),
  );
}
