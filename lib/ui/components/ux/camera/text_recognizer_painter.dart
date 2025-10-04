import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class TextRecognizerPainter extends StatelessWidget {
  final RecognizedText rawText;
  final Function(String text) getScannedText;
  const TextRecognizerPainter({super.key, required this.getScannedText, required this.rawText});

  void processText() {
    debugPrint('process');
    getScannedText(rawText.text);
  }

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
