import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/widgets/card.dart' as own;
import 'package:material_ui/material_ui.dart';

class NetworkCard extends StatelessWidget {
  final void Function() onRefreshPressed;

  const NetworkCard({super.key, required this.onRefreshPressed});

  @override
  Widget build(BuildContext context) {
    return own.Card(
      border: Border.all(width: kDefaultCardBorderSize, color: Colors.yellow),
      child: Column(
        children: [
          const Icon(Icons.wifi_off_rounded, size: kNetworkCardImageWidth),
          Text(
            "No Internet connection",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: kErrorCardTextSpacing),
          Text(
            "Check your connection, then refresh the list.",
            style: Theme.of(context).textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: kErrorCardTextSpacing),
          ElevatedButton(
            onPressed: onRefreshPressed,
            child: Text(
              "Refresh",
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: Theme.of(context).colorScheme.onSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
