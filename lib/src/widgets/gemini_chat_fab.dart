// Apps that still use Flutter's built-in Material library are supported, so this
// package stays on it for now. material_ui apps: see the README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../controllers/chat_controller.dart';
import '../gemini/gemini_client.dart';
import '../models/gemini_chat_strings.dart';
import 'chat_sheet.dart';

/// A floating action button that opens an AI chat.
///
/// ```dart
/// Scaffold(
///   floatingActionButton: GeminiChatFab(
///     apiKey: 'YOUR_KEY',
///     systemPrompt: 'You are a helpful cooking assistant.',
///   ),
/// )
/// ```
class GeminiChatFab extends StatefulWidget {
  /// Creates a button that talks directly to the Gemini API.
  const GeminiChatFab({
    super.key,
    required String this.apiKey,
    this.systemPrompt,
    this.model = defaultGeminiModel,
    this.suggestions = const [],
    this.strings = const GeminiChatStrings(),
    this.icon = const Icon(Icons.auto_awesome),
    this.isExtended = true,
    this.keepHistory = true,
    this.onLinkTap,
    this.heroTag = 'gemini_chat_fab',
  }) : controller = null;

  /// Creates a button for a [controller] that you own and dispose.
  const GeminiChatFab.withController({
    super.key,
    required ChatController this.controller,
    this.suggestions = const [],
    this.strings = const GeminiChatStrings(),
    this.icon = const Icon(Icons.auto_awesome),
    this.isExtended = true,
    this.keepHistory = true,
    this.onLinkTap,
    this.heroTag = 'gemini_chat_fab',
  })  : apiKey = null,
        systemPrompt = null,
        model = defaultGeminiModel;

  /// A Gemini API key from https://aistudio.google.com/apikey.
  final String? apiKey;

  /// Describes how the assistant should behave.
  final String? systemPrompt;

  /// The Gemini model to use. The default works with a free key.
  final String model;

  /// The conversation to show, when created with [GeminiChatFab.withController].
  final ChatController? controller;

  /// Example questions shown before the first message.
  final List<String> suggestions;

  /// The text used in the button and the chat.
  final GeminiChatStrings strings;

  /// The icon on the button and next to the assistant's messages.
  final Widget icon;

  /// Whether the button shows its label next to the icon.
  final bool isExtended;

  /// Whether the conversation is still there when the chat is opened again.
  final bool keepHistory;

  /// Called with the address when a link in a reply is tapped.
  ///
  /// Links are shown as plain text when this is null.
  final ValueChanged<String>? onLinkTap;

  /// The hero tag of the button. Must be unique among the buttons on a screen.
  final Object? heroTag;

  @override
  State<GeminiChatFab> createState() => _GeminiChatFabState();
}

class _GeminiChatFabState extends State<GeminiChatFab> {
  ChatController? _ownController;
  bool _isOpen = false;

  /// Whether the settings changed since [_ownController] was created.
  bool _isOutdated = false;

  ChatController get _controller =>
      widget.controller ??
      (_ownController ??= ChatController(
        apiKey: widget.apiKey!,
        systemPrompt: widget.systemPrompt,
        model: widget.model,
      ));

  @override
  void didUpdateWidget(GeminiChatFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.apiKey != widget.apiKey ||
        oldWidget.systemPrompt != widget.systemPrompt ||
        oldWidget.model != widget.model ||
        oldWidget.controller != widget.controller) {
      _isOutdated = true;
      _replaceOutdatedController();
    }
  }

  // An open chat keeps its controller until it is closed.
  void _replaceOutdatedController() {
    if (!_isOutdated || _isOpen) return;
    _ownController?.dispose();
    _ownController = null;
    _isOutdated = false;
  }

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final controller = _controller;
    _isOpen = true;
    await showGeminiChat(
      context,
      controller: controller,
      suggestions: widget.suggestions,
      strings: widget.strings,
      icon: widget.icon,
      onLinkTap: widget.onLinkTap,
    );
    _isOpen = false;
    if (!mounted) return;
    if (!widget.keepHistory) controller.clearChat();
    _replaceOutdatedController();
  }

  bool _debugCheckMaterial() {
    if (Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        ) !=
        null) {
      return true;
    }
    throw FlutterError.fromParts([
      ErrorSummary('GeminiChatFab could not find a Material app above it.'),
      ErrorHint(
        'If your app uses package:material_ui, add this to its MaterialApp:\n'
        '  builder: (context, child) =>\n'
        '      MaterialUiCompatibilityBridge(child: child!),',
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    assert(_debugCheckMaterial());
    return FloatingActionButton.extended(
      heroTag: widget.heroTag,
      tooltip: widget.isExtended ? null : widget.strings.fabLabel,
      isExtended: widget.isExtended,
      icon: widget.icon,
      label: Text(widget.strings.fabLabel),
      onPressed: _open,
    );
  }
}
