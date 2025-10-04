import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_commons/src/input_image.dart';
import 'package:rebuild_scalable_ocr/core/platform_specific/camera/camera_control.dart';

class iOSCameraControl extends CameraControl {
  @override
  ImageFormatGroup getImageFormatGroup() {
    return ImageFormatGroup.bgra8888;
  }

  @override
  InputImageRotation? getInputImpageRotation(int sensorOrientation, CameraLensDirection lensDirection, DeviceOrientation deviceOrientation) {
    return InputImageRotationValue.fromRawValue(sensorOrientation);
  }
}