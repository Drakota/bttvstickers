import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/widgets/card.dart' as own;
import 'package:bttvstickers/widgets/refresh_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ErrorCard extends StatelessWidget {
  final void Function() onRefreshPressed;

  const ErrorCard({super.key, required this.onRefreshPressed});

  @override
  Widget build(BuildContext context) {
    return own.Card(
      border: Border.all(width: kDefaultCardBorderSize, color: Colors.red),
      child: Column(
        children: [
          SvgPicture.asset(
            "assets/icons/sadge.svg",
            colorFilter: ColorFilter.mode(
              Theme.of(context).colorScheme.onSurfaceVariant,
              BlendMode.srcIn,
            ),
            width: kErrorCardImageWidth,
          ),
          Text(
            "Something went wrong",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: kErrorCardTextSpacing),
          Text(
            "The emotes couldn't be loaded. Wait a bit, then refresh the list.",
            style: Theme.of(context).textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: kErrorCardTextSpacing),
          RefreshButton(onPressed: onRefreshPressed),
        ],
      ),
    );
  }
}
