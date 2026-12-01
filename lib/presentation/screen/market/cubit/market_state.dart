part of 'market_cubit.dart';

enum MarketStatus { connecting, live, failure }

class MarketState extends Equatable {
  const MarketState({
    this.status = MarketStatus.connecting,
    this.quotes = const {},
    this.config = const FeedConfigEntity(),
    this.throughput = 0,
    this.failure,
  });

  final MarketStatus status;
  final Map<String, QuoteEntity> quotes;
  final FeedConfigEntity config;
  final int throughput;
  final Failure? failure;

  MarketState copyWith({
    MarketStatus? status,
    Map<String, QuoteEntity>? quotes,
    FeedConfigEntity? config,
    int? throughput,
    Failure? failure,
  }) => MarketState(
    status: status ?? this.status,
    quotes: quotes ?? this.quotes,
    config: config ?? this.config,
    throughput: throughput ?? this.throughput,
    failure: failure ?? this.failure,
  );

  @override
  List<Object?> get props => [status, quotes, config, throughput, failure];
}
