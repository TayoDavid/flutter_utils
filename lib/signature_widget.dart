import 'package:flutter/material.dart';
import 'package:utils/signature/controller.dart';
import 'package:utils/signature/painter.dart';

class SignatureWidget extends StatelessWidget {
  final SignatureController controller;

  const SignatureWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return GestureDetector(
          onPanStart: (details) {
            controller.addPoint(details.localPosition);
          },
          onPanUpdate: (details) {
            controller.addPoint(details.localPosition);
          },
          onPanEnd: (details) {
            controller.addPoint(null);
          },
          child: CustomPaint(
            painter: SignaturePainter(points: controller.points),
            size: Size.infinite,
          ),
        );
      },
    );
  }
}
