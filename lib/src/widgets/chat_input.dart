// Apps that still use Flutter's built-in Material library are supported, so this
// package stays on it for now. material_ui apps: see the README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/gemini_chat_strings.dart';

/// The text field with its send and stop button.
class ChatInput extends StatefulWidget {
  const ChatInput({
    super.key,
    required this.strings,
    required this.isResponding,
    required this.onSend,
    required this.onStop,
  });

  final GeminiChatStrings strings;
  final bool isResponding;
  final ValueChanged<String> onSend;
  final VoidCallback onStop;

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    if (widget.isResponding || _text.text.trim().isEmpty) return;
    widget.onSend(_text.text);
    _text.clear();
  }

  /// On desktop, Enter sends and Shift+Enter starts a new line.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final isDesktop = switch (defaultTargetPlatform) {
      TargetPlatform.linux ||
      TargetPlatform.macOS ||
      TargetPlatform.windows =>
        true,
      _ => false,
    };
    if (!isDesktop ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.enter ||
        HardwareKeyboard.instance.isShiftPressed ||
        // Enter confirms a word while typing in, for example, Japanese.
        _text.value.isComposingRangeValid) {
      return KeyEventResult.ignored;
    }
    _send();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Focus(
                        canRequestFocus: false,
                        skipTraversal: true,
                        onKeyEvent: _onKey,
                        child: TextField(
                          controller: _text,
                          minLines: 1,
                          maxLines: 5,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.newline,
                          decoration: InputDecoration(
                            hintText: widget.strings.inputHint,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.fromLTRB(20, 16, 8, 16),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: ValueListenableBuilder(
                        valueListenable: _text,
                        builder: (context, value, _) =>
                            _buildButton(value.text),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (widget.strings.disclaimer.isNotEmpty && !isKeyboardOpen) ...[
              const SizedBox(height: 8),
              Text(
                widget.strings.disclaimer,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildButton(String text) {
    if (widget.isResponding) {
      return IconButton.filledTonal(
        tooltip: widget.strings.stop,
        icon: const Icon(Icons.stop),
        onPressed: widget.onStop,
      );
    }
    return IconButton.filled(
      tooltip: widget.strings.send,
      icon: const Icon(Icons.arrow_upward),
      onPressed: text.trim().isEmpty ? null : _send,
    );
  }
}
