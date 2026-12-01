part of 'watchlists_cubit.dart';

enum WatchlistsStatus { initial, loading, ready, failure }

class WatchlistsState extends Equatable {
  const WatchlistsState({
    this.status = WatchlistsStatus.initial,
    this.watchlists = const [],
    this.selectedId,
    this.failure,
  });

  final WatchlistsStatus status;
  final List<WatchlistEntity> watchlists;
  final String? selectedId;
  final Failure? failure;

  WatchlistEntity? get selected =>
      selectedId == null ? null : watchlistById(selectedId!);

  WatchlistEntity? watchlistById(String id) {
    for (final list in watchlists) {
      if (list.id == id) return list;
    }
    return null;
  }

  WatchlistsState copyWith({
    WatchlistsStatus? status,
    List<WatchlistEntity>? watchlists,
    String? Function()? selectedId,
    Failure? Function()? failure,
  }) => WatchlistsState(
    status: status ?? this.status,
    watchlists: watchlists ?? this.watchlists,
    selectedId: selectedId != null ? selectedId() : this.selectedId,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [status, watchlists, selectedId, failure];
}
