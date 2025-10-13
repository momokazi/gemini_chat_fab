import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/chat_controller.dart';
import '../widgets/message_bubble.dart';
import '../widgets/typing_indicator.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ChatController c = Get.find<ChatController>();
  final TextEditingController inputCtrl = TextEditingController();
  final ScrollController scrollCtrl = ScrollController();

  void _tryScroll() {
    if (!mounted) return;
    if (c.shouldScrollToBottom) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        scrollCtrl.animateTo(
          scrollCtrl.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
        c.markScrolled();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    c.messages.listen((_) => _tryScroll());
    c.isTyping.listen((_) => _tryScroll());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      //extendBody: true,
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Your Friendly Chatbot 🐛'),
        actions: [
          IconButton(
            tooltip: 'Clear chat',
            icon: const Icon(Icons.delete_outline),
            onPressed: c.clearChat,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [scheme.surface, scheme.surfaceContainerLowest],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Obx(
                  () => ListView.builder(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.only(top: 10, bottom: 10),
                    itemCount: c.messages.length + (c.isTyping.value ? 1 : 0),
                    itemBuilder: (ctx, i) {
                      if (i < c.messages.length) {
                        final m = c.messages[i];
                        return MessageBubble(text: m.text, isUser: m.isUser);
                      } else {
                        // typing row
                        return const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: TypingIndicator(),
                        );
                      }
                    },
                  ),
                ),
              ),
              _InputBar(
                controller: inputCtrl,
                onSend: (t) {
                  c.sendMessage(t);
                  inputCtrl.clear();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final void Function(String text) onSend;

  const _InputBar({required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: scheme.surface.withOpacity(0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.outlineVariant.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 6,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  hintText: 'Type your message...',
                  border: InputBorder.none,
                ),
                onSubmitted: (t) {
                  final trimmed = t.trim();
                  if (trimmed.isNotEmpty) onSend(trimmed);
                },
              ),
            ),
            const SizedBox(width: 6),
            FilledButton.icon(
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text('Send'),
              onPressed: () {
                final t = controller.text.trim();
                if (t.isNotEmpty) onSend(t);
              },
            ),
          ],
        ),
      ),
    );
  }
}
