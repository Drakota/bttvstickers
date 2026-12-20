import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/widgets/card.dart' as own;
import 'package:material_ui/material_ui.dart';
import 'package:in_app_review/in_app_review.dart';

class RateAppCard extends StatelessWidget {
  const RateAppCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final InAppReview inAppReview = InAppReview.instance;

    return own.Card(
      child: Row(
        children: [
          const Icon(Icons.star_outline_rounded, size: kNavBarIconHeight),
          const Spacer(
            flex: kIconFieldFlexSpacing,
          ),
          Text(
            "Rate this app",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Spacer(flex: 20),
        ],
      ),
      onTap: () {
        inAppReview.openStoreListing();
      },
    );
  }
}
