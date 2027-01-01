import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/widgets/settings_tile.dart';
import 'package:material_ui/material_ui.dart';

enum SetupStepState { waiting, current, done }

/// One numbered step, which shows its content while it's the current one.
class SetupStep extends StatelessWidget {
  final int number;
  final String title;
  final String description;
  final SetupStepState state;

  /// Keeps the content on screen once the step is done.
  final bool staysOpen;
  final Widget child;

  const SetupStep({
    super.key,
    required this.number,
    required this.title,
    required this.description,
    required this.state,
    this.staysOpen = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCurrent = state == SetupStepState.current;
    final isOpen = isCurrent || (staysOpen && state == SetupStepState.done);

    return AnimatedOpacity(
      opacity: state == SetupStepState.waiting ? kSetupWaitingOpacity : 1.0,
      duration: kSetupStepTime,
      child: Container(
        padding: const EdgeInsets.all(kSettingsSpacing),
        decoration: BoxDecoration(
          color: settingsControlColorOf(context),
          borderRadius: BorderRadius.circular(kSettingsGroupBorderRadius),
          border: Border.all(
            color: isCurrent ? colorScheme.secondary : Colors.transparent,
            width: kSetupStepBorderWidth,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _StepBadge(number: number, state: state),
                const SizedBox(width: kSetupBadgeSpacing),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: kSetupStepTime,
              alignment: Alignment.topCenter,
              child: isOpen
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: kSetupContentSpacing),
                        Text(description),
                        const SizedBox(height: kSetupContentSpacing),
                        child,
                      ],
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepBadge extends StatelessWidget {
  final int number;
  final SetupStepState state;

  const _StepBadge({required this.number, required this.state});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDone = state == SetupStepState.done;

    return Container(
      width: kSetupBadgeSize,
      height: kSetupBadgeSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone
            ? colorScheme.secondary
            : colorScheme.surfaceContainerHighest,
      ),
      child: isDone
          ? Icon(
              Icons.check_rounded,
              size: kSetupBadgeIconSize,
              color: colorScheme.onSecondary,
              semanticLabel: "Done",
            )
          : Text(
              "$number",
              style: const TextStyle(fontWeight: FontWeight.w700),
              textScaler: TextScaler.noScaling,
            ),
    );
  }
}
