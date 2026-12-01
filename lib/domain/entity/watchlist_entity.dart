import 'package:equatable/equatable.dart';

class WatchlistEntity extends Equatable {
  const WatchlistEntity({
    required this.id,
    required this.name,
    this.symbols = const [],
  });

  final String id;
  final String name;
  final List<String> symbols;

  bool get isEmpty => symbols.isEmpty;
  int get length => symbols.length;

  bool contains(String symbol) => symbols.contains(symbol);

  WatchlistEntity renamed(String name) =>
      WatchlistEntity(id: id, name: name, symbols: symbols);

  WatchlistEntity withSymbol(String symbol, {int? at}) {
    if (contains(symbol)) return this;
    final next = [...symbols];
    next.insert((at ?? next.length).clamp(0, next.length), symbol);
    return _withSymbols(next);
  }

  WatchlistEntity withoutSymbol(String symbol) {
    if (!contains(symbol)) return this;
    return _withSymbols(symbols.where((s) => s != symbol).toList());
  }

  /// Moves the symbol at [from] so that it ends up at index [to].
  WatchlistEntity withSymbolMoved(int from, int to) {
    final inRange = from >= 0 && from < length && to >= 0 && to < length;
    if (!inRange || from == to) return this;
    final next = [...symbols];
    next.insert(to, next.removeAt(from));
    return _withSymbols(next);
  }

  WatchlistEntity _withSymbols(List<String> next) =>
      WatchlistEntity(id: id, name: name, symbols: List.unmodifiable(next));

  @override
  List<Object> get props => [id, name, symbols];
}
