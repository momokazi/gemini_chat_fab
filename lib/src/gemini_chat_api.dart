// lib/src/gemini_chat_api.dart

import 'package:get/get.dart';
import 'controllers/chat_controller.dart';

/// The main class for initializing the Gemini Chat service.
class GeminiChat {
  /// Initializes the Gemini Chat service.
  ///
  /// This must be called once, typically in `main()`, before using the package.
  /// The [apiKey] is your Google AI API key for the Gemini model.
  static void init({required String apiKey}) {
    Get.put(ChatController(apiKey: apiKey));
  }
}