import 'package:trading_app/data/model/instrument_model.dart';
import 'package:trading_app/data/model/price_tick_model.dart';

abstract interface class MarketFeedSource {
  List<InstrumentModel> get instruments;

  Stream<PriceTickModel> get ticks;

  /// How many prices the feed has sent since it was created.
  int get emittedTicks;

  void start({required int ticksPerSecondPerStock});

  Future<void> dispose();
}
