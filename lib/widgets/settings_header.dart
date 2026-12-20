import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/widgets/layered_page.dart';
import 'package:material_ui/material_ui.dart';

// Drawn over the home screen's header, so it has to match it at the start
// of the animation
class SettingsHeader extends StatelessWidget {
  final Animation<double> animation;

  const SettingsHeader({Key? key, required this.animation}) : super(key: key);

  Widget _buildHomeContent(BuildContext context) {
    return Stack(
      children: [
        Center(
          child: Image.asset(
            "assets/icons/logo.png",
            width: kLayerLogoSize,
            height: kLayerLogoSize,
          ),
        ),
        Positioned(
          top: 0,
          bottom: 0,
          right: kLayerButtonInset,
          width: kLayerHeaderHeight,
          child: Icon(
            Icons.settings_rounded,
            size: kDefaultIconSize,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsContent(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: kLayerButtonInset),
        IconButton(
          tooltip: "Back",
          iconSize: kDefaultIconSize,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        Expanded(
          child: Center(
            child: Text(
              "Settings",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
        // Same width as the back button, to keep the title centered
        const SizedBox(width: kLayerButtonInset + kMinInteractiveDimension),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      color: headerColorOf(context),
      height: topInset + kLayerHeaderHeight,
      padding: EdgeInsets.only(top: topInset),
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) => Stack(
          children: [
            Opacity(
              opacity: 1.0 - animation.value,
              child: _buildHomeContent(context),
            ),
            Opacity(
              opacity: animation.value,
              child: Transform.translate(
                offset: Offset(
                  0.0,
                  kSettingsHeaderSlideDistance * (1.0 - animation.value),
                ),
                child: _buildSettingsContent(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
