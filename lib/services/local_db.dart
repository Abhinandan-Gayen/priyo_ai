import 'package:hive_flutter/hive_flutter.dart';
import 'package:priyo_ai/models/message_model.dart'; 

class LocalDBService {
  static const String _boxName = 'chatBox';

  static Future<void> initDB() async {
    await Hive.initFlutter();
    Hive.registerAdapter(MessageAdapter());
    await Hive.openBox<Message>(_boxName);
  }

  static List<Message> getMessages() {
    final box = Hive.box<Message>(_boxName);
    return box.values.toList();
  }

  static void saveMessage(Message message) {
    final box = Hive.box<Message>(_boxName);
    box.add(message);
  }

  // ==========================================
  // নতুন ফাংশন: টিক মার্ক আপডেট করার জন্য
  // ==========================================
  static void updateMessage(int index, Message message) {
    final box = Hive.box<Message>(_boxName);
    if (index >= 0 && index < box.length) {
      box.putAt(index, message);
    }
  }

  static Future<void> clearAllMessages() async {
    final box = Hive.box<Message>(_boxName);
    await box.clear();
  }
}