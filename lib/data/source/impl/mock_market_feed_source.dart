import 'dart:async';
import 'dart:math';

import 'package:trading_app/data/model/instrument_model.dart';
import 'package:trading_app/data/model/price_tick_model.dart';
import 'package:trading_app/data/simulation/instrument_seeds.dart';
import 'package:trading_app/data/simulation/price_simulator.dart';
import 'package:trading_app/data/source/def/market_feed_source.dart';

/// Fake market feed: sends a new price for each stock at the chosen rate.
///
/// Each stock keeps its own timing, and every gap is randomly a bit shorter
/// or longer than normal, so stocks don't all update at the same moment.
/// A timer wakes up every few milliseconds and sends a price for each stock
/// whose turn has come. It checks a stopwatch for the real time instead of
/// counting how often it woke up, because phone timers aren't precise
/// enough and would send too few prices at high rates.
class MockMarketFeedSource implements MarketFeedSource {
  MockMarketFeedSource(
    this._simulator, {
    Random? random,
    List<InstrumentModel>? instruments,
  }) : _random = random ?? Random(),
       _instruments = instruments ?? InstrumentSeeds.all {
    for (final instrument in _instruments) {
      _prices[instrument.symbol] = instrument.openPaise;
    }
  }

  static const _pumpInterval = Duration(milliseconds: 8);
  static const _jitter = 0.35;

  final PriceSimulator _simulator;
  final Random _random;
  final List<InstrumentModel> _instruments;
  final _prices = <String, int>{};
  final _dueAtMicros = <String, int>{};
  final _controller = StreamController<PriceTickModel>.broadcast(sync: true);
  final _clock = Stopwatch();

  Timer? _pump;
  int _ticksPerSecondPerStock = 1;
  int _emittedTicks = 0;

  @override
  List<InstrumentModel> get instruments => _instruments;

  @override
  Stream<PriceTickModel> get ticks => _controller.stream;

  @override
  int get emittedTicks => _emittedTicks;

  int get _intervalMicros =>
      Duration.microsecondsPerSecond ~/ _ticksPerSecondPerStock;

  @override
  void start({required int ticksPerSecondPerStock}) {
    _stop();
    _ticksPerSecondPerStock = max(1, ticksPerSecondPerStock);
    _clock
      ..reset()
      ..start();
    for (final instrument in _instruments) {
      _dueAtMicros[instrument.symbol] = _random.nextInt(_intervalMicros);
    }
    _pump = Timer.periodic(_pumpInterval, (_) => _pumpTicks());
  }

  @override
  Future<void> dispose() async {
    _stop();
    await _controller.close();
  }

  void _stop() {
    _pump?.cancel();
    _pump = null;
    _clock.stop();
  }

  void _pumpTicks() {
    final now = _clock.elapsedMicroseconds;
    for (final instrument in _instruments) {
      final dueAt = _dueAtMicros[instrument.symbol]!;
      if (dueAt > now) continue;
      _emitTick(instrument);
      final next = dueAt + _nextIntervalMicros();
      _dueAtMicros[instrument.symbol] = next > now ? next : now + 1;
    }
  }

  int _nextIntervalMicros() {
    final spread = 1 + _jitter * (2 * _random.nextDouble() - 1);
    return (_intervalMicros * spread).round();
  }

  void _emitTick(InstrumentModel instrument) {
    final price = _simulator.nextPrice(
      currentPaise: _prices[instrument.symbol]!,
      referencePaise: instrument.previousClosePaise,
      volatility: instrument.volatility,
      ticksPerSecond: _ticksPerSecondPerStock,
    );
    _prices[instrument.symbol] = price;
    _emittedTicks++;
    _controller.add(
      PriceTickModel(symbol: instrument.symbol, pricePaise: price),
    );
  }
}
