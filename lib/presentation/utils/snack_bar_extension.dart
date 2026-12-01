import 'package:material_ui/material_ui.dart';

extension SnackBarExtension on BuildContext {
  static const _duration = Duration(seconds: 4);

  /// Snack bars with an action persist by default in this Flutter version;
  /// `persist: false` makes the Undo prompt time out like any other message.
  void showMessage(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final action = actionLabel != null && onAction != null
        ? SnackBarAction(label: actionLabel, onPressed: onAction)
        : null;
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          duration: _duration,
          persist: false,
        ),
      );
  }
}
