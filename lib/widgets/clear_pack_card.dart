import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/widgets/card.dart' as own;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ClearPackCard extends StatelessWidget {
  const ClearPackCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final pack = Provider.of<Pack>(context);

    return Consumer<Pack>(
      builder: (context, settings, child) => own.Card(
        child: Row(
          children: [
            const Icon(Icons.delete_outline, size: kNavBarIconHeight),
            const Spacer(
              flex: kIconFieldFlexSpacing,
            ),
            Text(
              "Clear pack",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Spacer(flex: 20),
          ],
        ),
        border: Border.all(
          width: kDefaultCardBorderSize,
          color: Colors.yellow,
        ),
        onTap: () {
          pack.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Pack cleared successfully...",
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSecondary,
                    ),
              ),
              duration: kDefaultSnackBarLifetime,
            ),
          );
        },
      ),
    );
  }
}
