import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/domain/entity/feed_config_entity.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';
import 'package:trading_app/domain/usecase/market/observe_feed_throughput_usecase.dart';
import 'package:trading_app/domain/usecase/market/observe_quotes_usecase.dart';
import 'package:trading_app/domain/usecase/market/start_market_feed_usecase.dart';
import 'package:trading_app/domain/usecase/market/update_feed_config_usecase.dart';

part 'market_state.dart';

class MarketCubit extends Cubit<MarketState> {
  MarketCubit(
    this._startFeed,
    this._observeQuotes,
    this._observeThroughput,
    this._updateFeedConfig,
  ) : super(const MarketState());

  final StartMarketFeedUseCase _startFeed;
  final ObserveQuotesUseCase _observeQuotes;
  final ObserveFeedThroughputUseCase _observeThroughput;
  final UpdateFeedConfigUseCase _updateFeedConfig;

  StreamSubscription<Map<String, QuoteEntity>>? _quotesSubscription;
  StreamSubscription<int>? _throughputSubscription;

  Future<void> start() async {
    if (_quotesSubscription != null) return;
    _quotesSubscription = _observeQuotes(
      const NoParams(),
    ).listen((quotes) => emit(state.copyWith(quotes: quotes)));
    _throughputSubscription = _observeThroughput(
      const NoParams(),
    ).listen((ticks) => emit(state.copyWith(throughput: ticks)));

    final result = await _startFeed(const NoParams());
    if (isClosed) return;
    result.fold(
      (failure) =>
          emit(state.copyWith(status: MarketStatus.failure, failure: failure)),
      (_) => emit(state.copyWith(status: MarketStatus.live)),
    );
  }

  Future<void> tickRateSelected(int ticksPerSecondPerStock) async {
    final result = await _updateFeedConfig(
      FeedConfigEntity(ticksPerSecondPerStock: ticksPerSecondPerStock),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (applied) => emit(state.copyWith(config: applied)),
    );
  }

  @override
  Future<void> close() async {
    await _quotesSubscription?.cancel();
    await _throughputSubscription?.cancel();
    return super.close();
  }
}
