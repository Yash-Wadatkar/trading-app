import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/common/di/injection.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/screen/holdings/cubit/holdings_cubit.dart';
import 'package:trading_app/presentation/screen/holdings/widgets/holding_row.dart';
import 'package:trading_app/presentation/screen/holdings/widgets/holdings_header.dart';
import 'package:trading_app/presentation/screen/holdings/widgets/holdings_sort_bar.dart';
import 'package:trading_app/presentation/screen/holdings/widgets/portfolio_summary_card.dart';
import 'package:trading_app/presentation/screen/shell/cubit/shell_cubit.dart';
import 'package:trading_app/presentation/ui/empty_state.dart';

class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HoldingsCubit>()..start(),
      child: BlocBuilder<HoldingsCubit, HoldingsState>(
        buildWhen: (previous, current) {
          final statusChanged = previous.status != current.status;
          final emptinessChanged = previous.isEmpty != current.isEmpty;
          return statusChanged || emptinessChanged;
        },
        builder: (context, state) {
          if (state.status == HoldingsStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          }
          if (state.isEmpty) {
            return Column(
              children: [
                const HoldingsHeader(),
                Expanded(
                  child: EmptyState(
                    icon: Icons.account_balance_wallet_outlined,
                    title: StringManager.noHoldingsTitle,
                    message: StringManager.noHoldingsMessage,
                    actionLabel: StringManager.browseMarkets,
                    onAction: () => context.read<ShellCubit>().tabSelected(
                      ShellTab.markets,
                    ),
                  ),
                ),
              ],
            );
          }
          return CustomScrollView(
            key: const PageStorageKey('holdings'),
            slivers: [
              const SliverToBoxAdapter(child: HoldingsHeader()),
              const SliverToBoxAdapter(child: PortfolioSummaryCard()),
              const SliverToBoxAdapter(child: HoldingsSortBar()),
              _buildHoldingsList(),
              const SliverToBoxAdapter(child: SizedBox(height: Space.xl)),
            ],
          );
        },
      ),
    );
  }
}

/// The list itself only redraws when the order of rows changes. Each row
/// updates its own live numbers.
Widget _buildHoldingsList() {
  return BlocBuilder<HoldingsCubit, HoldingsState>(
    buildWhen: (previous, current) =>
        !listEquals(previous.symbols, current.symbols),
    builder: (context, state) => SliverList.separated(
      itemCount: state.symbols.length,
      itemBuilder: (_, index) => HoldingRow(
        key: ValueKey(state.symbols[index]),
        symbol: state.symbols[index],
      ),
      separatorBuilder: (_, _) =>
          const Divider(indent: Space.lg, endIndent: Space.lg),
    ),
  );
}
