import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}

final class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Could not access device storage']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class InsufficientFundsFailure extends Failure {
  const InsufficientFundsFailure([
    super.message = 'Not enough cash for this order at the latest price',
  ]);
}

final class InsufficientHoldingsFailure extends Failure {
  const InsufficientHoldingsFailure([
    super.message = 'You can\'t sell more shares than you hold',
  ]);
}

final class PriceUnavailableFailure extends Failure {
  const PriceUnavailableFailure([
    super.message = 'No live price is available for this stock',
  ]);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Something went wrong']);
}
