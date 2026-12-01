import 'package:trading_app/domain/entity/watchlist_entity.dart';

enum WatchlistNameIssue { empty, tooLong, duplicate }

abstract final class WatchlistNamePolicy {
  static const maxLength = 24;

  static final _whitespace = RegExp(r'\s+');

  static String normalize(String raw) =>
      raw.trim().replaceAll(_whitespace, ' ');

  static WatchlistNameIssue? validate(
    String raw,
    Iterable<WatchlistEntity> existing, {
    String? excludeId,
  }) {
    final name = normalize(raw);
    if (name.isEmpty) return WatchlistNameIssue.empty;
    if (name.length > maxLength) return WatchlistNameIssue.tooLong;
    final taken = existing.any((list) {
      final isOtherList = list.id != excludeId;
      final hasSameName = list.name.toLowerCase() == name.toLowerCase();
      return isOtherList && hasSameName;
    });
    return taken ? WatchlistNameIssue.duplicate : null;
  }
}
