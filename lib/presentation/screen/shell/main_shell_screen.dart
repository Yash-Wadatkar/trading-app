import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/screen/holdings/holdings_screen.dart';
import 'package:trading_app/presentation/screen/market/market_screen.dart';
import 'package:trading_app/presentation/screen/shell/cubit/shell_cubit.dart';
import 'package:trading_app/presentation/screen/watchlist/watchlist_screen.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = context.select((ShellCubit cubit) => cubit.state.tab);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (tab) {
          ShellTab.markets => const MarketScreen(),
          ShellTab.watchlists => const WatchlistScreen(),
          ShellTab.holdings => const HoldingsScreen(),
        },
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: ColorManager.outline)),
        ),
        child: NavigationBar(
          selectedIndex: tab.index,
          onDestinationSelected: (index) =>
              context.read<ShellCubit>().tabSelected(ShellTab.values[index]),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.show_chart_rounded),
              label: StringManager.tabMarkets,
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmarks_outlined),
              selectedIcon: Icon(Icons.bookmarks_rounded),
              label: StringManager.tabWatchlists,
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet_rounded),
              label: StringManager.tabHoldings,
            ),
          ],
        ),
      ),
    );
  }
}
