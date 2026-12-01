class WatchlistModel {
  const WatchlistModel({
    required this.id,
    required this.name,
    required this.symbols,
  });

  final String id;
  final String name;
  final List<String> symbols;

  static WatchlistModel? tryParse(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    final symbols = json['symbols'];
    if (id is! String || name is! String || symbols is! List) return null;
    return WatchlistModel(
      id: id,
      name: name,
      symbols: symbols.whereType<String>().toList(),
    );
  }

  Map<String, Object> toJson() => {'id': id, 'name': name, 'symbols': symbols};
}
