// import 'package:flutter_tts/flutter_tts.dart';

// class TtsService {
//   final FlutterTts _flutterTts = FlutterTts();

//   TtsService() {
//     _initTts();
//   }

//   // TTS Engine setup kora
//   void _initTts() async {
//     await _flutterTts.setLanguage("en-US"); // English e bolbe
//     await _flutterTts.setSpeechRate(0.5);   // Kotha bolar speed (0.0 theke 1.0)
//     await _flutterTts.setVolume(1.0);       // Volume max
//     await _flutterTts.setPitch(1.2);        // Pitch ektu bariye dile female voice er moto shonay
//   }

//   // Text ke voice e play kora
//   Future<void> speak(String text) async {
//     await _flutterTts.speak(text);
//   }

//   // Voice play bondho kora
//   Future<void> stop() async {
//     await _flutterTts.stop();
//   }
// }