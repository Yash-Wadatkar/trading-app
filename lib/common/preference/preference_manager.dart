import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app/common/error/exceptions.dart';
import 'package:trading_app/common/preference/preference_keys.dart';

class PreferenceManager {
  PreferenceManager(this._prefs);

  final SharedPreferences _prefs;

  String? getWatchlists() => _prefs.getString(PreferenceKeys.watchlists);

  Future<void> setWatchlists(String json) =>
      _write(PreferenceKeys.watchlists, json);

  String? getPortfolio() => _prefs.getString(PreferenceKeys.portfolio);

  Future<void> setPortfolio(String json) =>
      _write(PreferenceKeys.portfolio, json);

  Future<void> _write(String key, String value) async {
    final saved = await _prefs.setString(key, value);
    if (!saved) throw const StorageException();
  }
}
