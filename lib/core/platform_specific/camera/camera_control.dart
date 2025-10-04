import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

abstract class CameraControl {
  ImageFormatGroup getImageFormatGroup();

  InputImageRotation? getInputImpageRotation(int sensorOrientation, CameraLensDirection lensDirection, DeviceOrientation deviceOrientation);

  bool isInputImageGoodFormat(InputImageFormat? imageFormat) {
    return getImageFormatGroup() == imageFormat;
  }
}