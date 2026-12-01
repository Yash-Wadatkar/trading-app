import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/service/watchlist_name_policy.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';

/// Stateful only because it has to keep the text field's controller and
/// the form's key alive.
/// [Form] shows the error messages by itself, so setState is never used.
class WatchlistNameDialog extends StatefulWidget {
  const WatchlistNameDialog({
    super.key,
    required this.title,
    required this.confirmLabel,
    required this.validator,
    this.initialName = '',
  });

  final String title;
  final String confirmLabel;
  final String? Function(String value) validator;
  final String initialName;

  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String confirmLabel,
    required String? Function(String value) validator,
    String initialName = '',
  }) => showDialog<String>(
    context: context,
    builder: (_) => WatchlistNameDialog(
      title: title,
      confirmLabel: confirmLabel,
      validator: validator,
      initialName: initialName,
    ),
  );

  @override
  State<WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<WatchlistNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          maxLength: WatchlistNamePolicy.maxLength,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: const InputDecoration(
            hintText: StringManager.watchlistNameHint,
          ),
          validator: (value) => widget.validator(value ?? ''),
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(StringManager.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
