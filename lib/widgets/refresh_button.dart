import 'package:material_ui/material_ui.dart';

class RefreshButton extends StatelessWidget {
  final void Function() onPressed;

  const RefreshButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(
        "Refresh",
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: Theme.of(context).colorScheme.onSecondary),
      ),
    );
  }
}
