import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/screen/watchlist/cubit/watchlists_cubit.dart';
import 'package:trading_app/presentation/screen/watchlist/watchlist_actions.dart';
import 'package:trading_app/presentation/screen/watchlist/widgets/watchlist_body.dart';
import 'package:trading_app/presentation/screen/watchlist/widgets/watchlist_header.dart';
import 'package:trading_app/presentation/screen/watchlist/widgets/watchlist_tabs.dart';
import 'package:trading_app/presentation/ui/empty_state.dart';
import 'package:trading_app/presentation/utils/snack_bar_extension.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<WatchlistsCubit, WatchlistsState>(
      listenWhen: (previous, current) {
        final isReady = current.status == WatchlistsStatus.ready;
        final hasFailure = current.failure != null;
        final isNewFailure = previous.failure != current.failure;
        return isReady && hasFailure && isNewFailure;
      },
      listener: (context, state) {
        context.showMessage(StringManager.failure(state.failure!));
        context.read<WatchlistsCubit>().failureShown();
      },
      child: BlocBuilder<WatchlistsCubit, WatchlistsState>(
        buildWhen: (previous, current) {
          final statusChanged = previous.status != current.status;
          final emptinessChanged =
              previous.watchlists.isEmpty != current.watchlists.isEmpty;
          return statusChanged || emptinessChanged;
        },
        builder: (context, state) => switch (state.status) {
          WatchlistsStatus.initial || WatchlistsStatus.loading => const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          WatchlistsStatus.failure => EmptyState(
            icon: Icons.cloud_off_rounded,
            title: StringManager.loadFailedTitle,
            message: StringManager.failure(state.failure!),
            actionLabel: StringManager.retry,
            onAction: context.read<WatchlistsCubit>().load,
          ),
          WatchlistsStatus.ready when state.watchlists.isEmpty => EmptyState(
            icon: Icons.bookmarks_outlined,
            title: StringManager.noWatchlistsTitle,
            message: StringManager.noWatchlistsMessage,
            actionLabel: StringManager.createWatchlist,
            onAction: () => WatchlistActions.create(context),
          ),
          WatchlistsStatus.ready => const Column(
            children: [
              WatchlistHeader(),
              WatchlistTabs(),
              Expanded(child: WatchlistBody()),
            ],
          ),
        },
      ),
    );
  }
}
