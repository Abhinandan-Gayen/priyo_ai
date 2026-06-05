// import 'package:speech_to_text/speech_to_text.dart';

// class SttService {
//   final SpeechToText _speechToText = SpeechToText();
//   bool _isInitialized = false;

//   // STT Engine start kora
//   Future<void> initSpeech() async {
//     _isInitialized = await _speechToText.initialize(
//       onError: (error) => print("STT Error: $error"),
//       onStatus: (status) => print("STT Status: $status"),
//     );
//   }

//   // Kotha shona suru kora r text ta callback er maddhome ferot dewa
//   Future<void> startListening(Function(String) onResult) async {
//     if (!_isInitialized) {
//       await initSpeech();
//     }
    
//     if (_isInitialized) {
//       await _speechToText.listen(
//         onResult: (result) {
//           onResult(result.recognizedWords);
//         },
//       );
//     }
//   }

//   // Kotha shona bondho kora
//   Future<void> stopListening() async {
//     await _speechToText.stop();
//   }

//   bool get isListening => _speechToText.isListening;
// }