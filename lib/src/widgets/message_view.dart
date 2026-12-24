// Apps that still use Flutter's built-in Material library are supported, so this
// package stays on it for now. material_ui apps: see the README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../models/chat_exception.dart';
import '../models/chat_message.dart';
import '../models/gemini_chat_strings.dart';
import 'assistant_avatar.dart';
import 'typing_indicator.dart';

/// One message in the conversation.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.message,
    required this.strings,
    required this.icon,
    required this.onLinkTap,
    required this.onRetry,
  });

  final ChatMessage message;
  final GeminiChatStrings strings;
  final Widget icon;
  final ValueChanged<String>? onLinkTap;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: message.isUser ? _buildUser(context) : _buildAssistant(context),
    );
  }

  Widget _buildUser(BuildContext context) {
    final theme = Theme.of(context);
    const round = Radius.circular(20);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 48),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: const BorderRadiusDirectional.only(
              topStart: round,
              topEnd: round,
              bottomStart: round,
              bottomEnd: Radius.circular(6),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SelectionArea(
              child: Text(
                message.text,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: theme.colorScheme.onPrimaryContainer),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAssistant(BuildContext context) {
    final isStreaming = message.status == ChatMessageStatus.streaming;
    final hasText = message.text.isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AssistantAvatar(size: 28, icon: icon),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasText) _buildMarkdown(context),
                if (isStreaming)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: TypingIndicator(label: strings.typing),
                  )
                else ...[
                  if (message.status == ChatMessageStatus.failed)
                    _buildError(context),
                  _buildActions(context),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMarkdown(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final body = theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurface);
    final onLinkTap = this.onLinkTap;
    return SelectionArea(
      child: MarkdownBody(
        data: message.text,
        onTapLink: onLinkTap == null
            ? null
            : (_, href, __) {
                if (href != null) onLinkTap(href);
              },
        // Replies must not be able to load pictures from any address.
        imageBuilder: (_, __, alt) => Text(alt ?? '', style: body),
        styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
          p: body,
          listBullet: body,
          a: onLinkTap == null
              ? body
              : body?.copyWith(
                  color: scheme.primary,
                  decoration: TextDecoration.underline,
                ),
          h1: theme.textTheme.titleLarge,
          h2: theme.textTheme.titleMedium,
          h3: theme.textTheme.titleSmall,
          code: theme.textTheme.bodyMedium?.copyWith(
            fontFamily: 'monospace',
            backgroundColor: scheme.surfaceContainerHigh,
          ),
          codeblockPadding: const EdgeInsets.all(14),
          codeblockDecoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          blockquoteDecoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          tableBorder: TableBorder.all(color: scheme.outlineVariant),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        strings.errorMessage(message.error ?? ChatErrorType.unknown),
        style: theme.textTheme.bodyMedium
            ?.copyWith(color: scheme.onErrorContainer),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (message.text.isNotEmpty)
          _CopyButton(text: message.text, strings: strings),
        if (message.status == ChatMessageStatus.stopped)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              strings.stopped,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        if (onRetry != null)
          TextButton.icon(
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(strings.retry),
            onPressed: onRetry,
          ),
      ],
    );
  }
}

class _CopyButton extends StatefulWidget {
  const _CopyButton({required this.text, required this.strings});

  final String text;
  final GeminiChatStrings strings;

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    _reset?.cancel();
    setState(() {
      _reset = Timer(const Duration(seconds: 2), () {
        setState(() => _reset = null);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final copied = _reset != null;
    return IconButton(
      tooltip: copied ? widget.strings.copied : widget.strings.copy,
      iconSize: 18,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      icon: Icon(copied ? Icons.check : Icons.copy_outlined),
      onPressed: _copy,
    );
  }
}
