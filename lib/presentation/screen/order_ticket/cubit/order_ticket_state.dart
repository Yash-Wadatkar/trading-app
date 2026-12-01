part of 'order_ticket_cubit.dart';

enum OrderTicketStatus { editing, submitting, placed }

class OrderTicketState extends Equatable {
  const OrderTicketState({
    required this.symbol,
    this.side = OrderSide.buy,
    this.quantityInput = '',
    this.quote,
    this.cash = const MoneyEntity.zero(),
    this.heldQuantity = 0,
    this.status = OrderTicketStatus.editing,
    this.failure,
    this.receipt,
  });

  final String symbol;
  final OrderSide side;
  final String quantityInput;
  final QuoteEntity? quote;
  final MoneyEntity cash;
  final int heldQuantity;
  final OrderTicketStatus status;

  /// Why the order was rejected on submit, e.g. the price moved and you no
  /// longer have enough cash.
  final Failure? failure;
  final OrderReceiptEntity? receipt;

  int? get quantity => QuantityParser.parse(quantityInput).toNullable();

  QuantityIssue? get quantityIssue =>
      QuantityParser.parse(quantityInput).getLeft().toNullable();

  /// Estimated order value at the current price. The real order uses the
  /// price at the moment you submit.
  MoneyEntity? get orderValue {
    final quantity = this.quantity;
    final quote = this.quote;
    if (quantity == null || quote == null) return null;
    return quote.ltp.times(quantity);
  }

  OrderIssue? get orderIssue {
    final quantity = this.quantity;
    final quote = this.quote;
    if (quantity == null || quote == null) return null;
    return OrderValidator.check(
      side: side,
      quantity: quantity,
      price: quote.ltp,
      cash: cash,
      heldQuantity: heldQuantity,
    );
  }

  bool get canSubmit {
    final isEditing = status == OrderTicketStatus.editing;
    final hasPrice = quote != null;
    final hasValidQuantity = quantity != null;
    final passesChecks = orderIssue == null;
    return isEditing && hasPrice && hasValidQuantity && passesChecks;
  }

  OrderTicketState copyWith({
    OrderSide? side,
    String? quantityInput,
    QuoteEntity? Function()? quote,
    MoneyEntity? cash,
    int? heldQuantity,
    OrderTicketStatus? status,
    Failure? Function()? failure,
    OrderReceiptEntity? receipt,
  }) => OrderTicketState(
    symbol: symbol,
    side: side ?? this.side,
    quantityInput: quantityInput ?? this.quantityInput,
    quote: quote != null ? quote() : this.quote,
    cash: cash ?? this.cash,
    heldQuantity: heldQuantity ?? this.heldQuantity,
    status: status ?? this.status,
    failure: failure != null ? failure() : this.failure,
    receipt: receipt ?? this.receipt,
  );

  @override
  List<Object?> get props => [
    symbol,
    side,
    quantityInput,
    quote,
    cash,
    heldQuantity,
    status,
    failure,
    receipt,
  ];
}
