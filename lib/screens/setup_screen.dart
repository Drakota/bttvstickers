import 'dart:async';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/keyboard_status.dart';
import 'package:bttvstickers/services/error_reporter.dart';
import 'package:bttvstickers/services/keyboard_setup.dart';
import 'package:bttvstickers/widgets/navbar.dart';
import 'package:bttvstickers/widgets/setup/emote_test_box.dart';
import 'package:bttvstickers/widgets/setup/setup_step.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class SetupScreen extends StatefulWidget {
  static const routeName = "/setup";

  const SetupScreen({super.key});

  static Route<void> route() => MaterialPageRoute(
    settings: const RouteSettings(name: routeName),
    builder: (context) => const SetupScreen(),
  );

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _testBoxFocus = FocusNode();
  late final KeyboardSetup _keyboardSetup;
  late final StreamSubscription<KeyboardStatus> _subscription;
  // Null until the phone answers, so no step is shown as the current one yet
  KeyboardStatus? _status;
  bool _emoteSent = false;

  @override
  void initState() {
    super.initState();
    _keyboardSetup = Provider.of<KeyboardSetup>(context, listen: false);
    _subscription = _keyboardSetup.status.listen(
      _onStatusChanged,
      onError: _onStatusFailed,
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    _testBoxFocus.dispose();
    super.dispose();
  }

  void _onStatusChanged(KeyboardStatus status) {
    final wasJustSelected =
        status.isSelected && _status != null && !_status!.isSelected;
    setState(() => _status = status);
    // Opens the keyboard that was just picked, once its box is on screen
    if (wasJustSelected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _testBoxFocus.requestFocus();
      });
    }
  }

  // The steps still help when the phone can't tell which ones are done
  void _onStatusFailed(Object error, StackTrace stack) {
    _report(error, stack);
    setState(() => _status ??= const KeyboardStatus());
  }

  void _report(Object error, StackTrace stack) => Provider.of<ErrorReporter>(
    context,
    listen: false,
  ).report(error, stack, reason: 'while setting up the keyboard');

  void _onEmoteSent() {
    // Another keyboard can type in the box too
    if (_status?.isSelected ?? false) setState(() => _emoteSent = true);
  }

  Future<void> _openKeyboardSettings() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _keyboardSetup.openKeyboardSettings();
    } on PlatformException catch (error, stack) {
      if (mounted) _report(error, stack);
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't open the keyboard settings")),
      );
    }
  }

  // The number of the first step left, or null before the status is known
  int? get _currentStep => switch (_status) {
    null => null,
    // Sending one needed the keyboard, so switching back to another one
    // afterwards doesn't undo the setup
    _ when _emoteSent => 4,
    KeyboardStatus(isEnabled: false) => 1,
    KeyboardStatus(isSelected: false) => 2,
    _ => 3,
  };

  SetupStepState _stateOf(int step) {
    final current = _currentStep;
    if (current == null || step > current) return SetupStepState.waiting;
    return step == current ? SetupStepState.current : SetupStepState.done;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: NavBar(
        small: true,
        centerTitle: true,
        title: Text(
          "Set up the keyboard",
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        leading: IconButton(
          tooltip: "Close",
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kSettingsSpacing),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kSetupMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: kSetupStepSpacing,
                children: [
                  SetupStep(
                    number: 1,
                    title: "Turn on the keyboard",
                    description:
                        "Switch on $kAppTitle in your keyboard settings, then "
                        "come back here. Android shows a warning for every "
                        "keyboard you add.",
                    state: _stateOf(1),
                    child: FilledButton(
                      onPressed: _openKeyboardSettings,
                      child: const Text("Open keyboard settings"),
                    ),
                  ),
                  SetupStep(
                    number: 2,
                    title: "Switch to it",
                    description:
                        "Pick $kAppTitle from the list. You can go back to "
                        "your usual keyboard the same way.",
                    state: _stateOf(2),
                    child: FilledButton(
                      onPressed: _keyboardSetup.showKeyboardChooser,
                      child: const Text("Choose keyboard"),
                    ),
                  ),
                  SetupStep(
                    number: 3,
                    title: "Send your first emote",
                    description: "Tap the box, then an emote on the keyboard.",
                    state: _stateOf(3),
                    staysOpen: true,
                    child: EmoteTestBox(
                      focusNode: _testBoxFocus,
                      onEmoteSent: _onEmoteSent,
                    ),
                  ),
                  const _AddEmotesTip(),
                  if (_emoteSent)
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Done"),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddEmotesTip extends StatelessWidget {
  const _AddEmotesTip();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(kSettingsSpacing),
      child: Row(
        children: [
          Icon(Icons.touch_app_outlined, size: kSettingsRowIconSize),
          SizedBox(width: kSetupBadgeSpacing),
          Expanded(
            child: Text(
              "To add emotes to your keyboard, tap the ones you like in the "
              "app, then tap Save pack.",
            ),
          ),
        ],
      ),
    );
  }
}
