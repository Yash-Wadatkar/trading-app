import 'package:material_ui/material_ui.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';

class DeleteWatchlistDialog extends StatelessWidget {
  const DeleteWatchlistDialog({super.key, required this.name});

  final String name;

  static Future<bool> show(BuildContext context, String name) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => DeleteWatchlistDialog(name: name),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(StringManager.deleteWatchlist),
      content: Text(StringManager.deleteWatchlistMessage(name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(StringManager.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: ColorManager.loss,
            foregroundColor: ColorManager.onAccent,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text(StringManager.delete),
        ),
      ],
    );
  }
}
