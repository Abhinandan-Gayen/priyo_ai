import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:priyo_ai/controllers/providers/chat_controller.dart';
import 'package:priyo_ai/services/local_db.dart';
import 'package:provider/provider.dart';
import 'views/chat_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDBService.initDB();
  await dotenv.load(fileName: ".env");
  // LocalDBService.clearAllMessages();
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => ChatController())],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: ChatScreen(),
    );
  }
}
