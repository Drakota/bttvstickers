import 'package:bttvstickers/constants.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A chat-like box that takes what the keyboard sends and shows it above.
class EmoteTestBox extends StatefulWidget {
  final FocusNode focusNode;
  final void Function() onEmoteSent;

  const EmoteTestBox({
    super.key,
    required this.focusNode,
    required this.onEmoteSent,
  });

  @override
  State<EmoteTestBox> createState() => _EmoteTestBoxState();
}

class _EmoteTestBoxState extends State<EmoteTestBox> {
  Uint8List? _image;

  void _onContentInserted(KeyboardInsertedContent content) {
    setState(() => _image = content.data);
    widget.onEmoteSent();
  }

  // Android 7.0 can't send images to this box, so the keyboard types the
  // emote's name instead
  void _onTextChanged(String text) {
    if (text.isNotEmpty) widget.onEmoteSent();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final image = _image;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (image != null)
          Padding(
            padding: const EdgeInsets.only(bottom: kSetupContentSpacing),
            child: Align(
              alignment: Alignment.centerRight,
              child: Image.memory(
                image,
                height: kSetupSentEmoteHeight,
                gaplessPlayback: true,
                semanticLabel: "The emote you sent",
              ),
            ),
          ),
        TextField(
          focusNode: widget.focusNode,
          onChanged: _onTextChanged,
          contentInsertionConfiguration: ContentInsertionConfiguration(
            onContentInserted: _onContentInserted,
          ),
          decoration: InputDecoration(
            hintText: "Send an emote here",
            hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
            filled: true,
            fillColor: colorScheme.surfaceContainerHighest,
            contentPadding: kSetupTestBoxPadding,
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(kSetupTestBoxRadius),
              ),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
