import 'dart:async';

import 'package:trading_app/common/utils/frame_scheduler.dart';
import 'package:trading_app/common/utils/stream_utils.dart';
import 'package:trading_app/data/model/price_tick_model.dart';
import 'package:trading_app/data/mapping/quote_mapper.dart';
import 'package:trading_app/data/source/def/market_feed_source.dart';
import 'package:trading_app/domain/repository/market_repository.dart';
import 'package:trading_app/domain/entity/feed_config_entity.dart';
import 'package:trading_app/domain/entity/money_entity.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';

/// The one place every price in the app comes from.
///
/// Each new price is saved straight away, and the stock is marked as
/// changed. The screen isn't told on every price: once per frame, all the
/// changed stocks are sent together. So even if 100 prices arrive between
/// two frames, each stock's row redraws at most once.
class MarketRepositoryImpl implements MarketRepository {
  MarketRepositoryImpl(
    this._source,
    this._frameScheduler, {
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now {
    final openedAt = _now();
    for (final instrument in _source.instruments) {
      final quote = instrument.toOpeningQuote(openedAt);
      _latest[instrument.symbol] = quote;
      _published[instrument.symbol] = quote;
    }
    _snapshot = Map.unmodifiable(_published);
  }

  static const _throughputWindow = Duration(seconds: 1);

  final MarketFeedSource _source;
  final FrameScheduler _frameScheduler;
  final DateTime Function() _now;

  final _latest = <String, QuoteEntity>{};
  final _published = <String, QuoteEntity>{};
  final _dirty = <String>{};
  final _quotesController =
      StreamController<Map<String, QuoteEntity>>.broadcast();
  final _throughputController = StreamController<int>.broadcast();

  late Map<String, QuoteEntity> _snapshot;
  FeedConfigEntity _config = const FeedConfigEntity();
  StreamSubscription<PriceTickModel>? _tickSubscription;
  Timer? _throughputTimer;
  bool _flushScheduled = false;
  int _ticksAtLastSample = 0;

  @override
  FeedConfigEntity get config => _config;

  @override
  QuoteEntity? latestQuote(String symbol) => _latest[symbol];

  @override
  Stream<Map<String, QuoteEntity>> watchQuotes() =>
      currentThenUpdates(() => _snapshot, _quotesController.stream);

  @override
  Stream<int> watchThroughput() => _throughputController.stream;

  @override
  void start() {
    if (_tickSubscription != null) return;
    _tickSubscription = _source.ticks.listen(_onTick);
    _ticksAtLastSample = _source.emittedTicks;
    _throughputTimer = Timer.periodic(_throughputWindow, (_) => _sample());
    _applyConfig();
  }

  @override
  void updateConfig(FeedConfigEntity config) {
    _config = config;
    if (_tickSubscription != null) _applyConfig();
  }

  @override
  Future<void> dispose() async {
    _throughputTimer?.cancel();
    await _tickSubscription?.cancel();
    await _quotesController.close();
    await _throughputController.close();
  }

  void _applyConfig() =>
      _source.start(ticksPerSecondPerStock: _config.ticksPerSecondPerStock);

  void _onTick(PriceTickModel tick) {
    final current = _latest[tick.symbol];
    if (current == null) return;
    _latest[tick.symbol] = current.traded(MoneyEntity(tick.pricePaise));
    _dirty.add(tick.symbol);
    if (_flushScheduled) return;
    _flushScheduled = true;
    _frameScheduler.scheduleOnce(_flush);
  }

  void _flush() {
    _flushScheduled = false;
    final publishedAt = _now();
    var changed = false;
    for (final symbol in _dirty) {
      final latest = _latest[symbol]!;
      final shown = _published[symbol]!;
      if (latest.ltp == shown.ltp) continue;
      _published[symbol] = latest.publishedAfter(shown, publishedAt);
      changed = true;
    }
    _dirty.clear();
    if (!changed) return;
    _snapshot = Map.unmodifiable(_published);
    _quotesController.add(_snapshot);
  }

  void _sample() {
    final total = _source.emittedTicks;
    _throughputController.add(total - _ticksAtLastSample);
    _ticksAtLastSample = total;
  }
}
