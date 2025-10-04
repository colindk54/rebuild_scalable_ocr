import 'package:flutter/material.dart';
import 'package:rebuild_scalable_ocr/ui/orientation/device_orientation_builder.dart';

class AutoOrientationDisplay extends StatelessWidget {
  final List<Widget> children;

  const AutoOrientationDisplay({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return DeviceOrientationBuilder(
      builder: (BuildContext context, Orientation orientation) {
        if(orientation == Orientation.landscape) {
          return Row(children: children);
        }
        return Column(children: children,);
      },
    );
  }
}
