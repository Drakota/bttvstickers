import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote_provider.dart';
import 'package:material_ui/material_ui.dart';

/// Faintly tells where an emote comes from.
class ProviderMark extends StatelessWidget {
  final EmoteProvider provider;

  const ProviderMark({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Text(
      kProviderLabels[provider]!,
      style: TextStyle(
        fontSize: kProviderMarkFontSize,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurface
            .withValues(alpha: kProviderMarkOpacity),
      ),
    );
  }
}
