part of 'shell_cubit.dart';

enum ShellTab { markets, watchlists, holdings }

class ShellState extends Equatable {
  const ShellState({
    this.tab = ShellTab.markets,
    this.showPerformanceOverlay = false,
  });

  final ShellTab tab;
  final bool showPerformanceOverlay;

  ShellState copyWith({ShellTab? tab, bool? showPerformanceOverlay}) =>
      ShellState(
        tab: tab ?? this.tab,
        showPerformanceOverlay:
            showPerformanceOverlay ?? this.showPerformanceOverlay,
      );

  @override
  List<Object> get props => [tab, showPerformanceOverlay];
}
