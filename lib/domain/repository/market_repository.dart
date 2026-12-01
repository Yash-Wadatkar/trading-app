import 'package:trading_app/domain/entity/feed_config_entity.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';

abstract interface class MarketRepository {
  /// Sends all current prices straight away, then the latest prices again
  /// at most once per frame.
  Stream<Map<String, QuoteEntity>> watchQuotes();

  /// The very latest price, which can be newer than what's on screen.
  QuoteEntity? latestQuote(String symbol);

  /// How many prices the feed sent in the last second, once per second.
  Stream<int> watchThroughput();

  FeedConfigEntity get config;

  void start();

  void updateConfig(FeedConfigEntity config);

  Future<void> dispose();
}
