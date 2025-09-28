import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Mode anotasi
enum AnnotMode { view, draw, erase }

/// Bentuk coretan (free-hand / erase)
class Stroke {
  Stroke({
    required this.points,
    required this.color,
    required this.width,
    this.isEraser = false,
  });

  final List<Offset> points;
  final Color color;
  final double width;
  final bool isEraser;
}

/// Painter: render gambar, strokes, dan markers
class EditorPainter extends CustomPainter {
  EditorPainter({
    required this.image,
    required this.strokes,
    required this.currentStroke,
    required this.markers,
    required this.offset,
    required this.scale,
    required this.rotation,
  });

  final ui.Image? image;
  final List<Stroke> strokes;
  final Stroke? currentStroke;
  final List<Offset> markers;
  final Offset offset;
  final double scale;
  final double rotation;

  @override
  void paint(Canvas canvas, Size size) {
    // background
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black);

    // transform: center + pan + rotate + scale
    final center = Offset(size.width / 2, size.height / 2);
    canvas.save();
    canvas.translate(center.dx + offset.dx, center.dy + offset.dy);
    canvas.rotate(rotation);
    canvas.scale(scale);

    // gambar dasar (contain-fit, terpusat)
    if (image != null) {
      final imgW = image!.width.toDouble();
      final imgH = image!.height.toDouble();
      final dst = _contain(Size(imgW, imgH), size);
      final dstRect = Rect.fromCenter(
        center: Offset.zero,
        width: dst.width,
        height: dst.height,
      );
      final srcRect = Rect.fromLTWH(0, 0, imgW, imgH);
      canvas.drawImageRect(image!, srcRect, dstRect, Paint());
    } else {
      // placeholder
      final r = Rect.fromCenter(
        center: Offset.zero,
        width: size.width * .6,
        height: size.height * .6,
      );
      canvas.drawRect(r, Paint()..color = Colors.grey.shade800);
    }

    // layer khusus strokes (agar eraser pakai clear hanya memotong layer ini)
    final layerRect = Rect.fromCenter(
      center: Offset.zero,
      width: size.width * 2,
      height: size.height * 2,
    );
    canvas.saveLayer(layerRect, Paint());
    for (final s in strokes) {
      _drawStroke(canvas, s);
    }
    if (currentStroke != null) _drawStroke(canvas, currentStroke!);

    // markers di atas
    for (final m in markers) {
      _drawMarker(canvas, m);
    }

    canvas.restore(); // end layer
    canvas.restore(); // end transform
  }

  void _drawStroke(Canvas canvas, Stroke s) {
    if (s.points.isEmpty) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = s.width
      ..blendMode = s.isEraser ? BlendMode.clear : BlendMode.srcOver
      ..color = s.isEraser ? Colors.transparent : s.color;

    final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
    for (var i = 1; i < s.points.length; i++) {
      path.lineTo(s.points[i].dx, s.points[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  void _drawMarker(Canvas canvas, Offset p) {
    const r = 10.0;
    final paint = Paint()
      ..color = Colors.orangeAccent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(p.dx - r, p.dy), Offset(p.dx + r, p.dy), paint);
    canvas.drawLine(Offset(p.dx, p.dy - r), Offset(p.dx, p.dy + r), paint);
    canvas.drawCircle(p, r, paint);
  }

  Size _contain(Size src, Size dst) {
    final a = src.width / src.height;
    final b = dst.width / dst.height;
    if (a > b) {
      final w = dst.width;
      return Size(w, w / a);
    } else {
      final h = dst.height;
      return Size(h * a, h);
    }
  }

  @override
  bool shouldRepaint(covariant EditorPainter old) {
    return old.image != image ||
        old.strokes != strokes ||
        old.currentStroke != currentStroke ||
        old.markers != markers ||
        old.offset != offset ||
        old.scale != scale ||
        old.rotation != rotation;
  }
}
