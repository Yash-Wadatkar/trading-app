import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'shell_state.dart';

class ShellCubit extends Cubit<ShellState> {
  ShellCubit() : super(const ShellState());

  void tabSelected(ShellTab tab) => emit(state.copyWith(tab: tab));

  void performanceOverlayToggled() => emit(
    state.copyWith(showPerformanceOverlay: !state.showPerformanceOverlay),
  );
}
