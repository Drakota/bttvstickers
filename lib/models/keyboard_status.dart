/// Where the sticker keyboard stands in the phone's settings.
class KeyboardStatus {
  const KeyboardStatus({this.isEnabled = false, this.isSelected = false});

  /// Turned on in the keyboard settings, so it can be chosen.
  final bool isEnabled;

  /// The keyboard that opens right now.
  final bool isSelected;
}
