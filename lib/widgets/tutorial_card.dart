import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/screens/tutorial_screen.dart';
import 'package:bttvstickers/widgets/card.dart' as own;
import 'package:material_ui/material_ui.dart';

class TutorialCard extends StatelessWidget {
  const TutorialCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return own.Card(
      child: Row(
        children: [
          const Icon(Icons.help_outline, size: kNavBarIconHeight),
          const Spacer(
            flex: kIconFieldFlexSpacing,
          ),
          Text(
            "Tutorial",
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Spacer(flex: 20),
        ],
      ),
      onTap: () {
        Navigator.pushNamed(context, TutorialScreen.routeName);
      },
    );
  }
}
