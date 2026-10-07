import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';

class AssistantController extends ChangeNotifier {
  final List<ChatMessage> _messages = [
    const ChatMessage(
      text: 'Hello! I am your Canossa Assistant. Ask me about class conflicts, '
          'leaves, or substitute assignments.',
      isUser: false,
    ),
  ];

  List<ChatMessage> get messages => List.unmodifiable(_messages);

  void send(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _messages.add(ChatMessage(text: trimmed, isUser: true));
    // TODO: connect to a real assistant / the schedule data.
    _messages.add(const ChatMessage(
      text: '(Demo) The assistant is not connected to the schedule data yet.',
      isUser: false,
    ));
    notifyListeners();
  }
}
