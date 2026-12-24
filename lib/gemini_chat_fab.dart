/// A drop-in floating AI chat assistant powered by the Gemini API.
library;

export 'src/controllers/chat_controller.dart'
    show ChatController, ChatResponder;
export 'src/gemini/gemini_client.dart' show defaultGeminiModel;
export 'src/models/chat_exception.dart' show ChatErrorType, ChatException;
export 'src/models/chat_message.dart' show ChatMessage, ChatMessageStatus;
export 'src/models/gemini_chat_strings.dart' show GeminiChatStrings;
export 'src/widgets/chat_sheet.dart' show showGeminiChat;
export 'src/widgets/gemini_chat_fab.dart' show GeminiChatFab;
