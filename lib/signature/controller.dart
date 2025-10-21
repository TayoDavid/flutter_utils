import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class SignatureController extends ChangeNotifier {
  final List<Offset?> _points = [];

  List<Offset?> get points => List.unmodifiable(_points);

  void addPoint(Offset? point) {
    _points.add(point);
    notifyListeners();
  }

  void clear() {
    _points.clear();
    notifyListeners();
  }

  bool get isEmpty => _points.isEmpty;

  Future<ui.Image?> toImage() async {
    if (isEmpty) return null;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()
      ..color = Colors.black
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.0;

    // Find bounds
    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    for (final point in _points) {
      if (point != null) {
        minX = minX < point.dx ? minX : point.dx;
        minY = minY < point.dy ? minY : point.dy;
        maxX = maxX > point.dx ? maxX : point.dx;
        maxY = maxY > point.dy ? maxY : point.dy;
      }
    }

    final width = (maxX - minX).ceil() + 20;
    final height = (maxY - minY).ceil() + 20;

    canvas.drawRect(Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()), Paint()..color = Colors.white);

    for (int i = 0; i < _points.length - 1; i++) {
      if (_points[i] != null && _points[i + 1] != null) {
        canvas.drawLine(
          Offset(_points[i]!.dx - minX + 10, _points[i]!.dy - minY + 10),
          Offset(_points[i + 1]!.dx - minX + 10, _points[i + 1]!.dy - minY + 10),
          paint,
        );
      }
    }

    final picture = recorder.endRecording();
    return await picture.toImage(width, height);
  }

  Future<List<int>?> toPngBytes() async {
    final image = await toImage();
    if (image == null) return null;

    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }
}
