import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_commons/src/input_image.dart';
import 'package:rebuild_scalable_ocr/core/platform_specific/camera/camera_control.dart';

class AndroidCameraControl extends CameraControl {
  @override
  ImageFormatGroup getImageFormatGroup() {
    return ImageFormatGroup.nv21;
  }

  @override
  InputImageRotation? getInputImpageRotation(int sensorOrientation, CameraLensDirection lensDirection, DeviceOrientation deviceOrientation) {
    final orientations = {
      DeviceOrientation.portraitUp: 0,
      DeviceOrientation.landscapeLeft: 90,
      DeviceOrientation.portraitDown: 180,
      DeviceOrientation.landscapeRight: 270,
    };

    int? rotationCompensation = orientations[deviceOrientation];

    if (rotationCompensation == null) return null;
    if (lensDirection == CameraLensDirection.front) {
      // front-facing
      rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
    } else {
      // back-facing
      rotationCompensation = (sensorOrientation - rotationCompensation + 360) % 360;
    }
    return InputImageRotationValue.fromRawValue(rotationCompensation);
  }
}