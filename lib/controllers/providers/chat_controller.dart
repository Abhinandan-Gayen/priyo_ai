import 'package:flutter/material.dart';
import 'package:priyo_ai/models/message_model.dart';
import 'package:priyo_ai/services/api_service.dart';
import 'package:priyo_ai/services/local_db.dart';

class ChatController extends ChangeNotifier {
  List<Message> messages = [];
  bool isLoading = false;

  bool isTyping = false;
  bool showEmojiPicker = false;

  // Disappearing Message State
  bool isDisappearingMessagesOn = false;

  final ApiService _apiService = ApiService();

  ChatController() {
    _loadChatsFromDB();
  }

  void _loadChatsFromDB() {
    messages = LocalDBService.getMessages();
    if (messages.isEmpty) {
      final welcomeMsg = Message(
        text: "Hey... kayse hoo? 😊",
        isUser: false,
        isSystem: false,
      );
      messages.add(welcomeMsg);
      LocalDBService.saveMessage(welcomeMsg);
    }

    notifyListeners();
  }

  // --- Disappearing Messages Toggle ---
  void toggleDisappearingMessages() {
    isDisappearingMessagesOn = !isDisappearingMessagesOn;

    // সিস্টেম মেসেজ তৈরি করা
    String alertText = isDisappearingMessagesOn
        ? "Disappearing messages were turned on. New messages will disappear from this chat after 24 hours."
        : "Disappearing messages were turned off.";

    final systemMsg = Message(
      text: alertText,
      isUser: false,
      isSystem: true, // এটি সিস্টেম মেসেজ
    );

    messages.add(systemMsg);
    LocalDBService.saveMessage(systemMsg);

    notifyListeners();
  }

  // --- UI State Methods ---
  void setTyping(bool typing) {
    if (isTyping != typing) {
      isTyping = typing;
      notifyListeners();
    }
  }

  void toggleEmojiPicker() {
    showEmojiPicker = !showEmojiPicker;
    notifyListeners();
  }

  void hideEmojiPicker() {
    if (showEmojiPicker) {
      showEmojiPicker = false;
      notifyListeners();
    }
  }

  // --- Message Methods ---
  // --- Message Methods ---
  void sendMessage(String text) async {
    if (text.isEmpty) return;

    // 1. শুরুতে ১টি টিক (status: 0) দিয়ে মেসেজ সেভ করা
    final userMsg = Message(text: text, isUser: true, status: 0);
    messages.add(userMsg);
    LocalDBService.saveMessage(userMsg);
    final userMsgIndex = messages.length - 1; // মেসেজটির ইনডেক্স ট্র্যাক করা

    isLoading = true;
    notifyListeners();

    // 2. API কল করা
    String aiReply = await _apiService.getAiResponse(messages);

    if (aiReply.contains("Network error")) {
      messages[userMsgIndex].status = 0;
    } else if (aiReply.contains("Sorry babu")) {
      messages[userMsgIndex].status = 1;
    } else {
      messages[userMsgIndex].status = 2;
    }

    // লোকাল ডাটাবেসে টিক আপডেট করা
    LocalDBService.updateMessage(userMsgIndex, messages[userMsgIndex]);

    // AI এর মেসেজ অ্যাড করা
    final aiMsg = Message(text: aiReply, isUser: false);
    messages.add(aiMsg);
    LocalDBService.saveMessage(aiMsg);

    isLoading = false;
    notifyListeners();
  }

  void clearChatHistory() async {
    await LocalDBService.clearAllMessages();
    messages.clear();
    notifyListeners();
  }
}
