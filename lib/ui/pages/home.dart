import 'dart:async';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:rebuild_scalable_ocr/ui/components/loading_screen.dart';
import 'package:rebuild_scalable_ocr/ui/components/ux/camera/camera_builder.dart';
import 'package:rebuild_scalable_ocr/ui/orientation/auto_orientation_display.dart';
import 'package:rebuild_scalable_ocr/ui/orientation/device_orientation_builder.dart';

class Home extends StatelessWidget {
  Home({super.key});

  final StreamController<String> streamController = StreamController<String>();

  void setText(String text) {
    streamController.add(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<bool>(
          future: _getPermissions(),
          builder: (BuildContext context, AsyncSnapshot<bool> asyncSnapshot) {
            if (asyncSnapshot.connectionState == ConnectionState.waiting) {
              return LoadingScreen();
            }

            if (asyncSnapshot.data == false) {
              return Center(child: Text('Pas autorisé'));
            }

            return StreamBuilder(
              stream: streamController.stream,
              builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
                return AutoOrientationDisplay(
                  children: [
                    Expanded(child: CameraBuilder(getScannedText: setText)),
                    OrientationBuilder(
                      builder: (BuildContext context, Orientation orientation) {
                        if (orientation == Orientation.landscape) {
                          return VerticalDivider();
                        }
                        return Divider();
                      },
                    ),
                    Expanded(
                      child: DeviceOrientationBuilder(
                        builder:
                            (BuildContext context, Orientation orientation) {
                              return Container(
                                color: Colors.red,
                                height: orientation == Orientation.landscape
                                    ? MediaQuery.of(context).size.height
                                    : null,
                                width: orientation == Orientation.portrait
                                    ? MediaQuery.of(context).size.width
                                    : null,
                                child: Center(
                                  child: Text(
                                    snapshot.data != null ? snapshot.data! : "",
                                  ),
                                ),
                              );
                            },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<bool>? _getPermissions() async {
    PermissionStatus status = await Permission.camera.status;
    if (status == PermissionStatus.denied) {
      status = await Permission.camera.request();
    }

    Future.delayed(Duration(seconds: 3));
    if (status == PermissionStatus.denied) {
      return false;
    }
    return true;
  }
}
