import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/widgets/card.dart' as own;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NetworkCard extends StatelessWidget {
  final void Function() onRefreshPressed;

  NetworkCard({Key? key, onRefreshPressed})
      : onRefreshPressed = onRefreshPressed ?? (() => {}),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return own.Card(
      border: Border.all(
        width: kDefaultCardBorderSize,
        color: Colors.yellow,
      ),
      child: Column(
        children: [
          SvgPicture.asset(
            "assets/icons/broadcast.svg",
            colorFilter: ColorFilter.mode(
              Theme.of(context).colorScheme.onSurfaceVariant,
              BlendMode.srcIn,
            ),
            width: kNetworkCardImageWidth,
          ),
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
            child: Text(
              "Refresh",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSecondary,
                  ),
            ),
            onPressed: onRefreshPressed,
          ),
        ],
      ),
    );
  }
}
