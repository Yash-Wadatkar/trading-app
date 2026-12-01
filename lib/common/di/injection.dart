import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app/common/preference/preference_manager.dart';
import 'package:trading_app/common/utils/frame_scheduler.dart';
import 'package:trading_app/data/repository/market_repository_impl.dart';
import 'package:trading_app/data/repository/portfolio_repository_impl.dart';
import 'package:trading_app/data/repository/watchlist_repository_impl.dart';
import 'package:trading_app/data/simulation/price_simulator.dart';
import 'package:trading_app/data/source/def/market_feed_source.dart';
import 'package:trading_app/data/source/def/portfolio_local_source.dart';
import 'package:trading_app/data/source/def/watchlist_local_source.dart';
import 'package:trading_app/data/source/impl/mock_market_feed_source.dart';
import 'package:trading_app/data/source/impl/portfolio_local_source_impl.dart';
import 'package:trading_app/data/source/impl/watchlist_local_source_impl.dart';
import 'package:trading_app/domain/repository/market_repository.dart';
import 'package:trading_app/domain/repository/portfolio_repository.dart';
import 'package:trading_app/domain/repository/watchlist_repository.dart';
import 'package:trading_app/domain/usecase/market/observe_feed_throughput_usecase.dart';
import 'package:trading_app/domain/usecase/market/observe_quotes_usecase.dart';
import 'package:trading_app/domain/usecase/market/start_market_feed_usecase.dart';
import 'package:trading_app/domain/usecase/market/update_feed_config_usecase.dart';
import 'package:trading_app/domain/usecase/portfolio/observe_portfolio_usecase.dart';
import 'package:trading_app/domain/usecase/portfolio/place_order_usecase.dart';
import 'package:trading_app/domain/usecase/watchlist/get_watchlists_usecase.dart';
import 'package:trading_app/domain/usecase/watchlist/save_watchlists_usecase.dart';
import 'package:trading_app/presentation/screen/holdings/cubit/holdings_cubit.dart';
import 'package:trading_app/presentation/screen/market/cubit/market_cubit.dart';
import 'package:trading_app/presentation/screen/order_history/cubit/order_history_cubit.dart';
import 'package:trading_app/presentation/screen/order_ticket/cubit/order_ticket_cubit.dart';
import 'package:trading_app/presentation/screen/shell/cubit/shell_cubit.dart';
import 'package:trading_app/presentation/screen/watchlist/cubit/watchlists_cubit.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  final preferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(preferences);
  _registerCommon();
  _registerMarket();
  _registerWatchlist();
  _registerPortfolio();
  getIt.registerFactory(ShellCubit.new);
}

void _registerCommon() {
  getIt
    ..registerLazySingleton(() => PreferenceManager(getIt()))
    ..registerLazySingleton<FrameScheduler>(SchedulerFrameScheduler.new);
}

void _registerMarket() {
  getIt
    ..registerLazySingleton(PriceSimulator.new)
    ..registerLazySingleton<MarketFeedSource>(
      () => MockMarketFeedSource(getIt()),
      dispose: (source) => source.dispose(),
    )
    ..registerLazySingleton<MarketRepository>(
      () => MarketRepositoryImpl(getIt(), getIt()),
      dispose: (repository) => repository.dispose(),
    )
    ..registerFactory(() => StartMarketFeedUseCase(getIt()))
    ..registerFactory(() => ObserveQuotesUseCase(getIt()))
    ..registerFactory(() => ObserveFeedThroughputUseCase(getIt()))
    ..registerFactory(() => UpdateFeedConfigUseCase(getIt()))
    ..registerFactory(() => MarketCubit(getIt(), getIt(), getIt(), getIt()));
}

void _registerWatchlist() {
  getIt
    ..registerLazySingleton<WatchlistLocalSource>(
      () => WatchlistLocalSourceImpl(getIt()),
    )
    ..registerLazySingleton<WatchlistRepository>(
      () => WatchlistRepositoryImpl(getIt()),
    )
    ..registerFactory(() => GetWatchlistsUseCase(getIt()))
    ..registerFactory(() => SaveWatchlistsUseCase(getIt()))
    ..registerFactory(() => WatchlistsCubit(getIt(), getIt()));
}

void _registerPortfolio() {
  getIt
    ..registerLazySingleton<PortfolioLocalSource>(
      () => PortfolioLocalSourceImpl(getIt()),
    )
    ..registerLazySingleton<PortfolioRepository>(
      () => PortfolioRepositoryImpl(getIt()),
    )
    ..registerFactory(() => ObservePortfolioUseCase(getIt()))
    ..registerFactory(() => PlaceOrderUseCase(getIt(), getIt()))
    ..registerFactoryParam<OrderTicketCubit, String, void>(
      (symbol, _) => OrderTicketCubit(symbol, getIt(), getIt(), getIt()),
    )
    ..registerFactory(() => HoldingsCubit(getIt(), getIt()))
    ..registerFactory(() => OrderHistoryCubit(getIt()));
}
