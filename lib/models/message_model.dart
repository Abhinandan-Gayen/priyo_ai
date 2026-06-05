import 'package:hive/hive.dart';

class Message {
  final String text;
  final bool isSystem;
  final bool isUser;
  final DateTime timestamp;
  int status; // 0 = 1 Tick, 1 = 2 Gray Ticks, 2 = 2 Blue Ticks

  Message({
    required this.text,
    required this.isUser,
    this.isSystem = false,
    DateTime? timestamp,
    this.status = 0, // ডিফল্ট ১টি টিক
  }) : timestamp = timestamp ?? DateTime.now();
}

class MessageAdapter extends TypeAdapter<Message> {
  @override
  final int typeId = 0;

  @override
  Message read(BinaryReader reader) {
    final text = reader.readString();
    final isUser = reader.readBool();
    final isSystem = reader.readBool();
    final status = reader.readInt();
    final timestampStr = reader.readString(); // টাইম রিড করা

    return Message(
      text: text,
      isUser: isUser,
      isSystem: isSystem,
      status: status,
      timestamp: DateTime.parse(timestampStr),
    );
  }

  @override
  void write(BinaryWriter writer, Message obj) {
    writer.writeString(obj.text);
    writer.writeBool(obj.isUser);
    writer.writeBool(obj.isSystem);
    writer.writeInt(obj.status);
    writer.writeString(obj.timestamp.toIso8601String()); // টাইম সেভ করা
  }
}