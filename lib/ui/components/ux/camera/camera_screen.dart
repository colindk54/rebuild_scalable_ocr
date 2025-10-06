import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:rebuild_scalable_ocr/core/platform_specific/camera/camera_control.dart';
import 'package:rebuild_scalable_ocr/dependecy_injection.dart';
import 'package:rebuild_scalable_ocr/ui/components/ux/camera/text_recognizer_painter.dart';
import 'package:rebuild_scalable_ocr/ui/orientation/auto_orientation_display.dart';

class CameraScreen extends StatefulWidget {
  final CameraDescription camera;
  final Function(String text) getScannedText;

  const CameraScreen({
    super.key,
    required this.camera,
    required this.getScannedText,
  });

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final cameraPrev = GlobalKey();
  final thePainter = GlobalKey();
  final TextRecognizer textRecognizer = TextRecognizer();
  final CameraControl cameraControl = getIt.get<CameraControl>();
  final bool canProcess = true;
  bool isBusy = false;
  bool converting = false;
  double currentScale = 3;
  double baseScale = 3;
  CameraController? controller;
  bool streaming = false;

  @override
  void initState() {
    super.initState();
    debugPrint('init');
    startLiveFeed();
  }

  void startLiveFeed() async {
    controller = CameraController(
      widget.camera,
      ResolutionPreset.max,
      enableAudio: false,
      imageFormatGroup: cameraControl.getImageFormatGroup(),
    );

    await controller
        ?.initialize()
        .then((_) async {
          if (!mounted) {
            debugPrint('not mounted');
            return;
          }

          await startLiveStream();

          // controller?.startImageStream(_processCameraImage);
          setState(() {});
        })
        .catchError((Object e) {
          widget.getScannedText(e.toString());
          if (e is CameraException) {
            switch (e.code) {
              case 'CameraAccessDenied':
                debugPrint('User denied camera access.');
                break;
              default:
                debugPrint('Handle other errors.');
                break;
            }
          }
        });
  }

  Future startLiveStream() async {
    await controller?.startImageStream(_processCameraImage);
    setState(() {
      streaming = true;
    });
  }

  Future stopLiveStrean() async {
    await controller?.stopImageStream();
    setState(() {
      streaming = false;
    });
  }

  Future stopLiveFeed() async {
    await controller?.stopImageStream();
    await controller?.dispose();
    controller = null;
  }

  @override
  void dispose() {
    stopLiveFeed();
    super.dispose();
  }

  Future _processCameraImage(CameraImage image) async {
    print('cameraimage');
    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    final Size imageSize = Size(
      image.width.toDouble(),
      image.height.toDouble(),
    );

    final camera = widget.camera;

    final sensorOrientation = camera.sensorOrientation;

    InputImageRotation? imageRotation = cameraControl.getInputImpageRotation(
      sensorOrientation,
      camera.lensDirection,
      controller!.value.deviceOrientation,
    );

    if (imageRotation == null) return null;

    final InputImageFormat? imageFormat = InputImageFormatValue.fromRawValue(
      image.format.raw,
    );

    if (!cameraControl.isInputImageGoodFormat(imageFormat)) return null;

    if (image.planes.length != 1) return null;

    final planeData = InputImageMetadata(
      size: imageSize,
      rotation: imageRotation,
      format: imageFormat!,
      bytesPerRow: image.planes[0].bytesPerRow,
    );

    final inputImage = InputImage.fromBytes(bytes: bytes, metadata: planeData);

    processImage(inputImage);
  }

  Future<void> processImage(InputImage inputImage) async {
    if (!canProcess) return;
    if (isBusy) return;
    isBusy = true;

    final RecognizedText recognizedText = await textRecognizer.processImage(
      inputImage,
    );

    if (inputImage.metadata?.size != null &&
        inputImage.metadata?.rotation != null &&
        cameraPrev.currentContext != null) {
      var painter = TextRecognizerPainter(
        rawText: recognizedText,
        getScannedText: widget.getScannedText,
      );
      painter.processText();
      // final RenderBox renderBox =
      // cameraPrev.currentContext?.findRenderObject() as RenderBox;

      // var painter = TextRecognizerPainter(
      //     recognizedText,
      //     inputImage.metadata!.size,
      //     inputImage.metadata!.rotation,
      //     renderBox, (value) {
      //   widget.getScannedText(value);
      // }, getRawData: (value) {
      //   if (widget.getRawData != null) {
      //     widget.getRawData!(value);
      //   }
      // },
      //     boxBottomOff: widget.boxBottomOff,
      //     boxTopOff: widget.boxTopOff,
      //     boxRightOff: widget.boxRightOff,
      //     boxLeftOff: widget.boxRightOff,
      //     paintboxCustom: widget.paintboxCustom);
      //
      // customPaint = CustomPaint(painter: painter);
    } else {
      // customPaint = null;
    }

    Future.delayed(const Duration(milliseconds: 900)).then((value) {
      if (!converting) {
        isBusy = false;
      }

      if (mounted) {
        setState(() {});
      }
    });
  }

  Widget liveFeedBody() {
    final CameraController cameraController = controller!;
    const double previewAspectRatio = 0.5;
    return SizedBox(
      key: cameraPrev,
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.width / previewAspectRatio,
      child: AspectRatio(
        aspectRatio: 1 / previewAspectRatio,
        child: /*Transform.scale(
          scale: cameraController.value.aspectRatio / previewAspectRatio,
          child: */ Center(
          child: CameraPreview(cameraController) /*),*/,
        ),
      ),
    );
  }

  void toggleLiveFeed() {
    if(streaming) {
      stopLiveStrean();
      return;
    }

    startLiveStream();

  }

  @override
  Widget build(BuildContext context) {
    return controller == null ||
            controller?.value == null ||
            controller?.value.isInitialized == false
        ? Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.circular(17),
            ),
          )
        : Column(
            children: [
              Expanded(child: liveFeedBody()),
              AutoOrientationDisplay(
                children: [
                  TextButton(
                    onPressed: toggleLiveFeed,
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith<Color>(
                        (_) => streaming ? Colors.red : Colors.blue,
                      ),
                    ),
                    child: Text(
                      'Stream',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          );
  }
}
