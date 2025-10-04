import 'package:flutter/material.dart';
import 'package:rebuild_scalable_ocr/dependecy_injection.dart';
import 'package:rebuild_scalable_ocr/ui/pages/home.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  getItSetup();
  runApp(OCRApp());
}

class OCRApp extends StatelessWidget {
  const OCRApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(primarySwatch: Colors.blue),
      home: Home(),
    );
  }
}
