import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/common/di/injection.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/theme_manager.dart';
import 'package:trading_app/presentation/screen/market/cubit/market_cubit.dart';
import 'package:trading_app/presentation/screen/shell/cubit/shell_cubit.dart';
import 'package:trading_app/presentation/screen/shell/main_shell_screen.dart';
import 'package:trading_app/presentation/screen/watchlist/cubit/watchlists_cubit.dart';

class TradingApp extends StatelessWidget {
  const TradingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ShellCubit>()),
        BlocProvider(lazy: false, create: (_) => getIt<MarketCubit>()..start()),
        BlocProvider(
          lazy: false,
          create: (_) => getIt<WatchlistsCubit>()..load(),
        ),
      ],
      child: BlocSelector<ShellCubit, ShellState, bool>(
        selector: (state) => state.showPerformanceOverlay,
        builder: (context, showPerformanceOverlay) => MaterialApp(
          title: StringManager.appTitle,
          debugShowCheckedModeBanner: false,
          theme: ThemeManager.dark(),
          showPerformanceOverlay: showPerformanceOverlay,
          home: const MainShellScreen(),
        ),
      ),
    );
  }
}
