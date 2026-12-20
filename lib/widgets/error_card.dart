import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/widgets/card.dart' as own;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ErrorCard extends StatelessWidget {
  final String error;

  const ErrorCard({Key? key, this.error = ""}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return own.Card(
      border: Border.all(
        width: kDefaultCardBorderSize,
        color: Colors.red,
      ),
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
            "An error has occured!",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: kErrorCardTextSpacing),
          Text(
            "Send this to the developer",
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: kErrorCardTextSpacing),
          Text(
            error,
            style: TextStyle(
              color: Theme.of(context).colorScheme.secondary,
              fontFamily: 'CascadiaMono',
            ),
          )
        ],
      ),
    );
  }
}
