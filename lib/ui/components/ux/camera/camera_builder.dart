import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:rebuild_scalable_ocr/ui/components/loading_screen.dart';
import 'package:rebuild_scalable_ocr/ui/components/ux/camera/camera_screen.dart';

class CameraBuilder extends StatefulWidget {
  final Function(String text) getScannedText;
  const CameraBuilder({super.key, required this.getScannedText});

  @override
  State<CameraBuilder> createState() => _CameraBuilderState();
}

class _CameraBuilderState extends State<CameraBuilder> {
  List<CameraDescription> cameras = [];

  @override
  void initState() {
    super.initState();
    getCameras();
  }

  Future<void> getCameras() async {
    List<CameraDescription> cams = await availableCameras();
    setState(() {
      cameras = cams
          .where(
            (CameraDescription camera) =>
                camera.lensDirection == CameraLensDirection.back,
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (cameras.isNotEmpty) {
      return CameraScreen(camera: cameras.first, getScannedText: widget.getScannedText);
    }
    return const LoadingScreen();
  }
}
