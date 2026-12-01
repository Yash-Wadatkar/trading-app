import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/domain/resource/constant/portfolio_constants.dart';
import 'package:trading_app/domain/entity/money_entity.dart';
import 'package:trading_app/domain/entity/order_entity.dart';
import 'package:trading_app/domain/service/quantity_parser.dart';
import 'package:trading_app/domain/service/watchlist_name_policy.dart';
import 'package:trading_app/presentation/utils/formatters.dart';

abstract final class StringManager {
  static const appTitle = 'Trading App';

  static const tabMarkets = 'Markets';
  static const tabWatchlists = 'Watchlists';
  static const tabHoldings = 'Holdings';

  static const marketOverline = 'NSE · SIMULATED FEED';
  static const marketTitle = 'Markets';
  static const statusLive = 'LIVE';
  static const statusConnecting = 'OPENING';
  static const statusFailed = 'OFFLINE';
  static String perSecond(int ticks) => '$ticks/s';

  static const feedSettingsTitle = 'Feed simulator';
  static const feedSettingsSubtitle =
      'Every price in the app comes from this one feed. Raise the rate to '
      'stress-test rendering.';
  static const tickRateLabel = 'TICKS PER STOCK / SECOND';
  static String tickRateSummary(int total, int measured) =>
      '≈ $total ticks/s across all stocks · measured $measured/s';
  static const stressBadge = 'STRESS';
  static const performanceOverlay = 'Performance overlay';
  static const performanceOverlayHint = 'Show frame timing graphs';

  static const watchlistOverline = 'YOUR LISTS';
  static const watchlistTitle = 'Watchlists';
  static const addStocks = 'Add stocks';
  static const add = 'Add';
  static const newList = 'New list';
  static const newWatchlist = 'New watchlist';
  static const renameWatchlist = 'Rename watchlist';
  static const deleteWatchlist = 'Delete watchlist';
  static const rename = 'Rename';
  static const delete = 'Delete';
  static const create = 'Create';
  static const save = 'Save';
  static const cancel = 'Cancel';
  static const done = 'Done';
  static const undo = 'Undo';
  static const retry = 'Try again';
  static const remove = 'Remove';
  static const watchlistNameHint = 'e.g. Long term, Banks';
  static String deleteWatchlistMessage(String name) =>
      '"$name" and its stocks will be removed from this device.';
  static String removedSymbol(String symbol) => '$symbol removed';
  static String stockCount(int count) =>
      count == 1 ? '1 stock' : '$count stocks';
  static const manage = 'Manage';
  static String manageTitle(String name) => 'Manage $name';
  static String pickerSelection(int selected, int total) =>
      '$selected of $total on this list';
  static const reorderHint = 'Hold a row to reorder · swipe left to remove';

  static const emptyWatchlistTitle = 'Nothing on this list yet';
  static const emptyWatchlistMessage =
      'Pick from the 10 tracked stocks. Prices start streaming the moment '
      'you add them.';
  static const noWatchlistsTitle = 'No watchlists';
  static const noWatchlistsMessage =
      'Group the stocks you follow into lists you can reorder and revisit.';
  static const createWatchlist = 'Create a watchlist';
  static const loadFailedTitle = 'Couldn\'t load your watchlists';

  static const orderTicket = 'Order ticket';
  static const unknownStock = 'This stock is not tracked.';
  static const buy = 'Buy';
  static const sell = 'Sell';
  static const quantity = 'Quantity';
  static const quantityHint = 'Number of shares';
  static const marketPrice = 'Market price';
  static const orderValue = 'Order value';
  static const availableCash = 'Available cash';
  static const cashAfter = 'Cash after order';
  static const sharesHeld = 'Shares held';
  static const sharesAfter = 'Shares after order';
  static const marketOrderNote =
      'Market order · executes at the live price at the moment you submit';
  static String submitOrder(OrderSide side, int? quantity, String symbol) {
    final verb = side == OrderSide.buy ? buy : sell;
    return quantity == null ? '$verb $symbol' : '$verb $quantity $symbol';
  }

  static String? quantityIssue(QuantityIssue? issue) => switch (issue) {
    null || QuantityIssue.empty => null,
    QuantityIssue.notANumber => 'Use digits only',
    QuantityIssue.fractional => 'Whole shares only, no fractions',
    QuantityIssue.notPositive => 'Quantity must be at least 1',
    QuantityIssue.tooLarge =>
      'Maximum ${Formatters.quantity(PortfolioConstants.maxOrderQuantity)} '
          'shares per order',
  };

  static String insufficientFunds(MoneyEntity value, MoneyEntity cash) =>
      'Order value ${Formatters.money(value)} is more than your available '
      'cash of ${Formatters.money(cash)}';

  static String insufficientHoldings(String symbol, int held) => held == 0
      ? 'You don\'t hold any $symbol to sell'
      : 'You hold only ${Formatters.quantity(held)} $symbol';

  static const orderExecuted = 'Order executed';
  static String orderHeadline(OrderSide side, int quantity, String symbol) =>
      '${side == OrderSide.buy ? 'Bought' : 'Sold'} '
      '${Formatters.quantity(quantity)} $symbol';
  static const executedPrice = 'Executed at';
  static const orderId = 'Order ID';
  static const placedAt = 'Time';
  static const positionAfter = 'Position now';
  static const positionClosed = 'Closed';
  static String position(int quantity, MoneyEntity averageCost) =>
      '${Formatters.quantity(quantity)} @ ${Formatters.money(averageCost)} avg';
  static const viewHoldings = 'View holdings';

  static const holdingsOverline = 'PORTFOLIO';
  static const holdingsTitle = 'Holdings';
  static const currentValue = 'Current value';
  static const invested = 'Invested';
  static const totalPnl = 'Total P&L';
  static const cash = 'Cash';
  static const sortBy = 'Sort';
  static const sortPnl = 'P&L';
  static const sortValue = 'Value';
  static const sortSymbol = 'Symbol';
  static String holdingDetail(int quantity, MoneyEntity averageCost) =>
      '${Formatters.quantity(quantity)} sh · avg '
      '${Formatters.money(averageCost)}';
  static String ltpLabel(MoneyEntity ltp) => 'LTP ${Formatters.money(ltp)}';
  static const noHoldingsTitle = 'No holdings yet';
  static const noHoldingsMessage =
      'Buy from any stock\'s order ticket and it shows up here with live P&L.';
  static const browseMarkets = 'Browse markets';

  static const orderHistory = 'Order history';
  static const noOrdersTitle = 'No orders yet';
  static const noOrdersMessage = 'Every order you place is recorded here.';

  static String? watchlistNameIssue(WatchlistNameIssue? issue) =>
      switch (issue) {
        null => null,
        WatchlistNameIssue.empty => 'Give the list a name',
        WatchlistNameIssue.tooLong =>
          'Keep it under ${WatchlistNamePolicy.maxLength} characters',
        WatchlistNameIssue.duplicate =>
          'You already have a list with this name',
      };

  static String failure(Failure failure) => switch (failure) {
    StorageFailure() => 'Couldn\'t save to this device. Try again.',
    ValidationFailure(:final message) => message,
    InsufficientFundsFailure() =>
      'The price moved and you no longer have enough cash. Review and retry.',
    InsufficientHoldingsFailure() =>
      'You don\'t hold enough shares for this sell order.',
    PriceUnavailableFailure() => 'No live price yet. Try again in a moment.',
    UnexpectedFailure() => 'Something went wrong. Try again.',
  };
}
