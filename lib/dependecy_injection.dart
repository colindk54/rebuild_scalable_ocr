import 'package:get_it/get_it.dart';
import 'package:rebuild_scalable_ocr/core/platform_specific/camera/android_camera_control.dart';
import 'package:rebuild_scalable_ocr/core/platform_specific/camera/camera_control.dart';

GetIt getIt = GetIt.instance;

getItSetup() {
  getIt.registerLazySingleton<CameraControl>(() => AndroidCameraControl());
}