part of 'shell_cubit.dart';

enum ShellTab { markets, watchlists, holdings }

class ShellState extends Equatable {
  const ShellState({this.tab = ShellTab.markets});

  final ShellTab tab;

  ShellState copyWith({ShellTab? tab}) => ShellState(tab: tab ?? this.tab);

  @override
  List<Object> get props => [tab];
}
