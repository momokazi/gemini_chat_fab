// Apps that still use Flutter's built-in Material library are supported, so this
// package stays on it for now. material_ui apps: see the README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:flutter/rendering.dart' show ScrollDirection;

import '../controllers/chat_controller.dart';
import '../models/gemini_chat_strings.dart';
import 'assistant_avatar.dart';
import 'chat_input.dart';
import 'message_view.dart';

/// Opens the chat for [controller] in a bottom sheet.
///
/// Use this to open the chat from something other than `GeminiChatFab`.
/// Completes when the sheet is closed.
Future<void> showGeminiChat(
  BuildContext context, {
  required ChatController controller,
  List<String> suggestions = const [],
  GeminiChatStrings strings = const GeminiChatStrings(),
  Widget icon = const Icon(Icons.auto_awesome),
  ValueChanged<String>? onLinkTap,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    clipBehavior: Clip.antiAlias,
    backgroundColor: Theme.of(context).colorScheme.surface,
    constraints: const BoxConstraints(maxWidth: 720),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.94,
      child: ChatSheet(
        controller: controller,
        suggestions: suggestions,
        strings: strings,
        icon: icon,
        onLinkTap: onLinkTap,
      ),
    ),
  );
}

class ChatSheet extends StatefulWidget {
  const ChatSheet({
    super.key,
    required this.controller,
    required this.suggestions,
    required this.strings,
    required this.icon,
    required this.onLinkTap,
  });

  final ChatController controller;
  final List<String> suggestions;
  final GeminiChatStrings strings;
  final Widget icon;
  final ValueChanged<String>? onLinkTap;

  @override
  State<ChatSheet> createState() => _ChatSheetState();
}

class _ChatSheetState extends State<ChatSheet> {
  final _scroll = ScrollController();

  /// Whether the list follows the newest message. Scrolling up turns it off.
  bool _follow = true;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    _setFollow(true);
    widget.controller.sendMessage(text);
  }

  void _setFollow(bool value) {
    if (_follow != value) setState(() => _follow = value);
    if (value) _jumpToEnd();
  }

  void _jumpToEnd() {
    if (_scroll.hasClients && _scroll.position.extentAfter > 0) {
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    }
  }

  // Sent when a message grows or the keyboard opens.
  bool _onMetricsChanged(ScrollMetricsNotification notification) {
    if (notification.depth == 0 && _follow) _jumpToEnd();
    return false;
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    if (notification is UserScrollNotification &&
        notification.direction == ScrollDirection.forward) {
      _setFollow(false);
    } else if (notification is ScrollEndNotification &&
        notification.metrics.extentAfter < 8) {
      _setFollow(true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) => LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: widget.controller.messages.isEmpty
                    ? _buildWelcome(context)
                    : _buildMessages(context),
              ),
              ConstrainedBox(
                constraints:
                    BoxConstraints(maxHeight: constraints.maxHeight * 0.6),
                child: ChatInput(
                  strings: widget.strings,
                  isResponding: widget.controller.isResponding,
                  onSend: _send,
                  onStop: widget.controller.stop,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
      child: Row(
        children: [
          AssistantAvatar(size: 36, icon: widget.icon),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.strings.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          if (widget.controller.messages.isNotEmpty)
            IconButton(
              tooltip: widget.strings.newChat,
              icon: const Icon(Icons.edit_square),
              onPressed: widget.controller.clearChat,
            ),
          IconButton(
            tooltip: widget.strings.close,
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcome(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            AssistantAvatar(size: 64, icon: widget.icon),
            const SizedBox(height: 20),
            Text(
              widget.strings.welcomeTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              widget.strings.welcomeMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            if (widget.suggestions.isNotEmpty) ...[
              const SizedBox(height: 28),
              for (final suggestion in widget.suggestions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _Suggestion(
                    text: suggestion,
                    onTap: () => _send(suggestion),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMessages(BuildContext context) {
    final controller = widget.controller;
    final messages = controller.messages;
    return Stack(
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: _onMetricsChanged,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                return MessageView(
                  key: ValueKey(message.id),
                  message: message,
                  strings: widget.strings,
                  icon: widget.icon,
                  onLinkTap: widget.onLinkTap,
                  onRetry: index == messages.length - 1 && controller.canRetry
                      ? controller.retry
                      : null,
                );
              },
            ),
          ),
        ),
        if (!_follow)
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Center(
              child: IconButton.filledTonal(
                tooltip: widget.strings.jumpToLatest,
                icon: const Icon(Icons.arrow_downward),
                onPressed: () => _setFollow(true),
              ),
            ),
          ),
      ],
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Material(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
                const SizedBox(width: 12),
                Icon(
                  Icons.arrow_forward,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
