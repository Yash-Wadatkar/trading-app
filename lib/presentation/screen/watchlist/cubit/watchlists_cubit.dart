import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/common/error/failure.dart';
import 'package:trading_app/common/usecase/usecase.dart';
import 'package:trading_app/common/utils/id_generator.dart';
import 'package:trading_app/domain/entity/watchlist_entity.dart';
import 'package:trading_app/domain/service/watchlist_name_policy.dart';
import 'package:trading_app/domain/usecase/watchlist/get_watchlists_usecase.dart';
import 'package:trading_app/domain/usecase/watchlist/save_watchlists_usecase.dart';

part 'watchlists_state.dart';

/// Shows every change on screen first, so dragging and swiping feel
/// instant, then saves in the background. If saving fails, the user is told.
class WatchlistsCubit extends Cubit<WatchlistsState> {
  WatchlistsCubit(this._getWatchlists, this._saveWatchlists)
    : super(const WatchlistsState());

  final GetWatchlistsUseCase _getWatchlists;
  final SaveWatchlistsUseCase _saveWatchlists;

  Future<void> load() async {
    emit(state.copyWith(status: WatchlistsStatus.loading));
    final result = await _getWatchlists(const NoParams());
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: WatchlistsStatus.failure,
          failure: () => failure,
        ),
      ),
      (watchlists) => emit(
        state.copyWith(
          status: WatchlistsStatus.ready,
          watchlists: watchlists,
          selectedId: () => watchlists.firstOrNull?.id,
        ),
      ),
    );
  }

  void watchlistSelected(String id) {
    if (state.watchlistById(id) == null) return;
    emit(state.copyWith(selectedId: () => id));
  }

  WatchlistNameIssue? validateName(String name, {String? excludeId}) =>
      WatchlistNamePolicy.validate(
        name,
        state.watchlists,
        excludeId: excludeId,
      );

  void watchlistCreated(String rawName) {
    if (validateName(rawName) != null) return;
    final watchlist = WatchlistEntity(
      id: IdGenerator.next(),
      name: WatchlistNamePolicy.normalize(rawName),
    );
    _commit([...state.watchlists, watchlist], selectedId: () => watchlist.id);
  }

  void watchlistRenamed(String id, String rawName) {
    if (validateName(rawName, excludeId: id) != null) return;
    _update(id, (list) => list.renamed(WatchlistNamePolicy.normalize(rawName)));
  }

  void watchlistDeleted(String id) {
    final index = state.watchlists.indexWhere((list) => list.id == id);
    if (index < 0) return;
    final remaining = [...state.watchlists]..removeAt(index);
    final selectedId = state.selectedId != id
        ? state.selectedId
        : remaining.isEmpty
        ? null
        : remaining[index.clamp(0, remaining.length - 1)].id;
    _commit(remaining, selectedId: () => selectedId);
  }

  void symbolAdded(String watchlistId, String symbol) =>
      _update(watchlistId, (list) => list.withSymbol(symbol));

  /// Returns the removed position so the caller can offer an undo.
  int? symbolRemoved(String watchlistId, String symbol) {
    final index = state.watchlistById(watchlistId)?.symbols.indexOf(symbol);
    if (index == null || index < 0) return null;
    _update(watchlistId, (list) => list.withoutSymbol(symbol));
    return index;
  }

  void symbolRestored(String watchlistId, String symbol, int index) =>
      _update(watchlistId, (list) => list.withSymbol(symbol, at: index));

  void symbolMoved(String watchlistId, int from, int to) =>
      _update(watchlistId, (list) => list.withSymbolMoved(from, to));

  void failureShown() => emit(state.copyWith(failure: () => null));

  void _update(
    String id,
    WatchlistEntity Function(WatchlistEntity list) change,
  ) {
    final current = state.watchlistById(id);
    if (current == null) return;
    final updated = change(current);
    if (identical(updated, current)) return;
    _commit([
      for (final list in state.watchlists) list.id == id ? updated : list,
    ]);
  }

  void _commit(
    List<WatchlistEntity> watchlists, {
    String? Function()? selectedId,
  }) {
    emit(
      state.copyWith(
        watchlists: List.unmodifiable(watchlists),
        selectedId: selectedId,
      ),
    );
    unawaited(_persist(watchlists));
  }

  Future<void> _persist(List<WatchlistEntity> watchlists) async {
    final result = await _saveWatchlists(watchlists);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(failure: () => failure)),
      (_) {},
    );
  }
}
