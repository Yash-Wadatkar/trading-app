import 'package:equatable/equatable.dart';
import 'package:trading_app/domain/resource/constant/feed_constants.dart';

class FeedConfigEntity extends Equatable {
  const FeedConfigEntity({
    this.ticksPerSecondPerStock = FeedConstants.defaultTicksPerSecondPerStock,
  });

  final int ticksPerSecondPerStock;

  bool get isStressRate =>
      ticksPerSecondPerStock >= FeedConstants.stressTicksPerSecondPerStock;

  @override
  List<Object> get props => [ticksPerSecondPerStock];
}
