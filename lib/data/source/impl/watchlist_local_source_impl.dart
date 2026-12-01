import 'dart:convert';

import 'package:trading_app/common/preference/preference_manager.dart';
import 'package:trading_app/data/model/watchlist_model.dart';
import 'package:trading_app/data/source/def/watchlist_local_source.dart';

class WatchlistLocalSourceImpl implements WatchlistLocalSource {
  WatchlistLocalSourceImpl(this._preferences);

  final PreferenceManager _preferences;

  @override
  List<WatchlistModel>? read() {
    final raw = _preferences.getWatchlists();
    if (raw == null) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (decoded is! List) return null;
    return decoded.map(WatchlistModel.tryParse).nonNulls.toList();
  }

  @override
  Future<void> write(List<WatchlistModel> watchlists) =>
      _preferences.setWatchlists(
        jsonEncode([for (final watchlist in watchlists) watchlist.toJson()]),
      );
}
