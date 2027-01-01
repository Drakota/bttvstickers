import 'package:bttvstickers/constants.dart';
import 'package:material_ui/material_ui.dart';

/// Returns null when it's cancelled.
Future<String?> askPackName(
  BuildContext context, {
  required String title,
  required String action,
  String initialName = "",
}) => showDialog<String>(
  context: context,
  builder: (context) =>
      _PackNameDialog(title: title, action: action, initialName: initialName),
);

class _PackNameDialog extends StatefulWidget {
  final String title;
  final String action;
  final String initialName;

  const _PackNameDialog({
    required this.title,
    required this.action,
    required this.initialName,
  });

  @override
  State<_PackNameDialog> createState() => _PackNameDialogState();
}

class _PackNameDialogState extends State<_PackNameDialog> {
  late final _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return AlertDialog(
      title: Text(widget.title),
      // Short screens have little room left above the keyboard
      scrollable: true,
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: kPackNameMaxLength,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: "Name"),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          // The light accent is too pale for text on a light theme
          style: TextButton.styleFrom(foregroundColor: onSurface),
          child: const Text("Cancel"),
        ),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, child) => TextButton(
            onPressed: value.text.trim().isEmpty ? null : _submit,
            style: TextButton.styleFrom(foregroundColor: onSurface),
            child: child!,
          ),
          child: Text(widget.action),
        ),
      ],
    );
  }
}
