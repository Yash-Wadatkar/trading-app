# Trading App: a simulated NSE trading app

Trading App is a Flutter app for tracking and trading 10 NSE stocks against a live, simulated market feed. It has four features: **watchlists**, a **live market overview**, a **buy/sell ticket** and **holdings with live P&L**.

There is no backend. Prices come from a mock feed inside the app, and everything you create (watchlists, wallet, orders and holdings) is saved on the device.

## Contents

- [Getting started](#getting-started)
- [Features](#features)
- [Trying the key scenarios](#trying-the-key-scenarios)
- [Architecture](#architecture)
- [Design decisions](#design-decisions)
- [Edge cases handled](#edge-cases-handled)
- [Trade-offs and limitations](#trade-offs-and-limitations)

## Getting started

**Requirements**

- Flutter **stable** channel (built and tested on 3.50.1), Dart 3.12 or newer
- An Android emulator or device, or an iOS simulator

**Run**

```bash
flutter pub get
flutter run
```

That's all. There's no code generation, no API keys and no network access. The fonts (IBM Plex Sans and IBM Plex Mono, SIL Open Font License) are bundled in `assets/fonts/`, so the app looks the same offline.

**Starting state:** the wallet holds **₹10,00,000** and there are no watchlists or holdings. To start over, clear the app's storage or reinstall it.

## Features

The app has three tabs: **Markets**, **Watchlists** and **Holdings**. Tapping a stock row on any of them opens the buy/sell ticket for that stock.

### 1. Watchlists

- Create, rename and delete as many watchlists as you like.
- **Manage** opens a picker with all 10 stocks and their live prices. Tap a stock to add or remove it.
- Reorder by long-pressing a row, or by dragging its `⋮⋮` handle.
- Swipe a row left to remove it, with **Undo**.
- Each row shows the symbol, last price, change and change %, all updating live.
- Watchlists and their stocks are saved and restored after a restart.

### 2. Live prices

- The Markets tab lists all 10 stocks with LTP, change and change %.
- A price flashes **green** when it moves up and **red** when it moves down.
- Tap the **LIVE** chip in the header to open the feed simulator:
  - **Tick rate:** 1, 2, 5, 10 or 20 price updates per stock per second. 5 and above is marked **STRESS**.
  - **Performance overlay:** Flutter's frame-timing graphs, to check smoothness under load.
- The chip also shows the measured number of price updates per second.

### 3. Buy/Sell ticket

- Choose Buy or Sell and enter a quantity.
- The LTP, order value, cash after the order and shares after the order all update live as the price moves.
- Not enough cash, or not enough shares to sell, is shown inline and blocks submit.
- The order executes at the price **at the moment you submit**, and the confirmation screen shows the executed price, new cash balance, updated position and order ID.

### 4. Holdings

- Each row shows symbol, quantity, average cost, LTP, current value and P&L in ₹ and %, all updating live.
- Sort by **P&L** (the default, highest first), **current value** or **symbol**.
- A summary card at the top shows total invested, current value, total P&L (₹ and %) and available cash.
- The receipt icon opens the full **order history**.

### The 10 stocks

| Symbol | Company | Opens at |
|---|---|---|
| RELIANCE | Reliance Industries | ₹1,423.10 |
| TCS | Tata Consultancy Services | ₹3,444.20 |
| INFY | Infosys | ₹1,585.40 |
| HDFCBANK | HDFC Bank | ₹1,951.00 |
| ICICIBANK | ICICI Bank | ₹1,389.00 |
| SBIN | State Bank of India | ₹822.10 |
| ITC | ITC | ₹410.75 |
| LT | Larsen & Toubro | ₹3,612.00 |
| BHARTIARTL | Bharti Airtel | ₹1,946.00 |
| AXISBANK | Axis Bank | ₹1,154.80 |

## Trying the key scenarios

| To check | Do this |
|---|---|
| Smooth under load | Markets → tap **LIVE** → set the rate to **20** (200 updates/sec across all stocks) → turn on the performance overlay → scroll the list |
| Same price on two lists | Add the same stock to two watchlists and switch between them |
| Reordering keeps prices correct | Drag a row to a new position and watch its price keep updating |
| Data survives a restart | Create a list, place an order, close the app completely, then reopen it |
| Average price updates | Buy a stock twice at different prices, then check its average cost in Holdings |
| Selling everything | Sell your full quantity of a stock: it disappears from Holdings |
| Sort reacts to prices | Hold a few stocks, sort by P&L, and watch rows move as they cross from loss to gain |

## Architecture

The app follows **clean architecture**, with **cubits** (`flutter_bloc`) for state. The code is split into four layers at the top of `lib/`:

```
lib/
├── common/          Dependency injection, error types, UseCase base, preferences, utilities
├── domain/          Pure Dart business logic, with no Flutter or storage code
│   ├── entity/      Business objects: MoneyEntity, QuoteEntity, HoldingEntity, PortfolioEntity…
│   ├── repository/  Contracts: MarketRepository, WatchlistRepository, PortfolioRepository
│   ├── service/     Rules: OrderValidator, QuantityParser, WatchlistNamePolicy
│   ├── usecase/     One class per action, grouped into market/, watchlist/, portfolio/
│   └── resource/    Constants (stock list, limits) and inputs (OrderRequest)
├── data/            How data is produced and stored
│   ├── simulation/  PriceSimulator and each stock's opening price
│   ├── source/      def/ (interfaces) and impl/ (mock feed, local storage)
│   ├── model/       The JSON shapes saved on the device
│   ├── mapping/     Conversion between models and entities
│   └── repository/  Repository implementations
└── presentation/
    ├── manager/     Colours, text styles, spacing, theme and all UI strings
    ├── screen/      One folder per screen, each with its own cubit/ and widgets/
    └── ui/          Shared widgets: PriceFlash, QuoteBuilder, EmptyState…
```

**How a request flows:** widget → cubit → use case → repository (contract in `domain/`, implementation in `data/`) → data source.

**Error handling:** use cases return `Either<Failure, T>` (from `fpdart`). `Failure` is a sealed class, so the UI handles every error type in one exhaustive `switch`. Data sources throw exceptions; repositories catch them and return a `Failure`, so errors never crash a screen.

**Dependencies** are registered by hand in `common/di/injection.dart`, so there's no `build_runner` step.

| Package | Used for |
|---|---|
| `flutter_bloc` | State management (cubits) |
| `get_it` | Dependency injection |
| `fpdart` | `Either` for error handling |
| `equatable` | Value equality for entities and states |
| `shared_preferences` | Saving data on the device |
| `intl` | Indian number formatting (₹10,00,000) and dates |
| `uuid` | Unique IDs for watchlists and orders |

## Design decisions

### Money is stored in whole paise

`MoneyEntity` stores an `int` number of paise (₹1 = 100 paise). Prices, order values, cash, average cost and P&L are all whole-number arithmetic, so totals never end up a paisa off. Percentages are kept as whole numbers too (1.25% is stored as 125). The only decimals are inside the price simulator, and every price is rounded to a valid 5-paise step before it leaves. Amounts are displayed by building the text from rupees and paise separately, so a value like ₹10.299999 can never appear.

Holdings store the **total amount invested** rather than the average price. The average is worked out when needed (invested ÷ quantity), so it stays exact across any number of buys. Selling part of a holding reduces the invested amount in proportion, so the average cost of the remaining shares stays the same.

### One price feed, one screen update per frame

`MockMarketFeedSource` gives each stock its own update schedule at the chosen rate. Each gap is randomly up to 35% shorter or longer, so stocks don't all change at the same moment. Prices take small random steps with a gentle pull back toward the previous close, follow NSE's 5-paise tick size, and stay within a ±10% circuit band. The feed measures real elapsed time with a stopwatch rather than counting timer callbacks, so the rate stays accurate even though phone timers are imprecise.

`MarketRepositoryImpl` is the **only source of prices** in the app. Every new price is stored immediately, but the screen isn't told about each one. Once per frame, just before the screen is drawn (`SchedulerBinding.scheduleFrameCallback`), all the stocks that changed are sent together. At 200 updates per second, each stock still updates the UI at most once per frame. The feed runs for the whole lifetime of the app, so every screen shows current prices the moment it opens.

### Only the cells that change are redrawn

Rows don't listen to "the whole market". Each price cell uses a `BlocSelector` for its own stock, so a new TCS price redraws only TCS cells. Two watchlists showing the same stock read the same price object, so they can never disagree. Each flash animation sits inside a `RepaintBoundary`.

A flash starts only when a new price arrives. If a row scrolls back into view, the animation picks up where it should be by now, so an old price change never flashes again. Watchlist rows are tied to their stock, so after a reorder every row keeps showing its own live price. A removed row stops listening as soon as it leaves the screen.

### Orders execute at the price at the moment of submission

The ticket shows a live estimate, but `PlaceOrderUseCase` reads the **very latest price** at the moment you submit, which can be newer than what's on screen. Cash and holdings are checked again at that price using the same `OrderValidator` that drives the ticket's inline errors. If the price moved enough that you can no longer afford the order, it's rejected with a clear message instead of overdrawing the wallet.

The confirmation screen replaces the ticket, so pressing back can't submit the same order twice.

### Wallet, holdings and orders are saved together

All three live in one `PortfolioEntity` and are saved as a single JSON document. The repository saves to the device first and only then updates the app. If saving fails, nothing changes on screen except an error message.

### The holdings summary always matches the rows

`HoldingsCubit` works out every row, the summary totals and the sort order from the **same set of prices** in one pass, so the totals always equal the sum of the visible rows. The list itself only rebuilds when the row order changes, for example when a holding crosses from loss to gain under P&L sort. Each row updates its own numbers.

## Edge cases handled

- **Quantity input:** empty, non-numeric, fractional (`1.5`), zero, negative and over-limit (more than 1,00,000) quantities each get their own message under the field, and submit stays disabled.
- **Buying:** blocked when the order value is more than your available cash, with both amounts shown.
- **Selling:** blocked when you try to sell more than you hold, including stocks you don't own at all.
- **Selling everything:** the holding is removed, and the confirmation shows the position as closed.
- **Price moves during submit:** the order is checked again at the latest price and rejected if it's no longer affordable.
- **Watchlist names:** blank names, names over 24 characters and duplicate names (ignoring case) are rejected.
- **Deleting a watchlist:** the selection moves to a neighbouring list. Deleting the last one shows an empty state with a button to create a new list.
- **Damaged saved data:** a broken entry, an unknown stock or a duplicate ID is skipped instead of crashing. If the saved data can't be read at all, the app starts fresh.
- **Failed saves:** shown as a message. For orders, the previous wallet and holdings are kept unchanged.

## Trade-offs and limitations

- **Prices restart on every launch.** The simulator always starts from the same opening prices. Holdings, cash and orders are kept, so P&L is recalculated against the new session's prices.
- **The market is always open.** There are no trading hours, no order types other than market orders, and no brokerage or taxes.
- **Watchlist edits are shown before they're saved.** A reorder, swipe or rename appears instantly and is saved in the background. If that save fails, a message says so, but the screen keeps the edit until the next launch, which loads the last saved version. Undoing it would make a dragged row jump back mid-gesture, and failed local saves are rare, so instant feedback won. Orders work the other way around: they're saved first and shown second, because money should never show a state that wasn't stored.
- **Storage is `shared_preferences` with JSON.** The data is small and this needs no setup. A larger app would use a database.
