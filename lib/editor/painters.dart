import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Transparency checkerboard behind the photo (not part of the export)
class CheckerPainter extends CustomPainter {
  final bool dark;
  const CheckerPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    
    canvas.clipRect(Offset.zero&size); // fix for canvas over flowing issue
    // previous the canvas overflowing from right and bottom
    // i hope this will fix that and so i dont mess my head in this
    // 2 month old project 
    // I hope my past self added some comments in this code
    //
    // Hell yeah it worked

    const cell = 14.0;
    canvas.drawRect(Offset.zero & size, Paint()..color = dark ? const Color(0xFF2A2A2A) : const Color(0xFFE6E6E6));
    final tile = Paint()..color = dark ? const Color(0xFF353535) : const Color(0xFFD2D2D2);
    for (var y = 0; y * cell < size.height; y++) {
      for (var x = 0; x * cell < size.width; x++) {
        if ((x + y).isEven) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), tile);
        }
      }
    }
  }

  @override
  bool shouldRepaint(CheckerPainter old) => old.dark != dark;
}

/// Draws the photo stretched to fill its box. When gamma is active it draws
/// the photo a second time with screen/multiply (see EditController.gammaBlend).
/// The ColorFiltered widget around this painter then applies the matrix.
class PhotoPainter extends CustomPainter {
  final ui.Image image;
  final BlendMode? gammaMode;
  final double gammaAlpha;

  const PhotoPainter({
    required this.image,
    this.gammaMode,
    this.gammaAlpha = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final src = Rect.fromLTWH(
        0, 0, image.width.toDouble(), image.height.toDouble());
    final dst = Offset.zero & size;
    canvas.drawImageRect(
      image,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
    if (gammaMode != null && gammaAlpha > 0) {
      canvas.drawImageRect(
        image,
        src,
        dst,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..blendMode = gammaMode!
          ..color = Color.fromRGBO(255, 255, 255, gammaAlpha),
      );
    }
  }

  @override
  bool shouldRepaint(PhotoPainter old) =>
      old.image != image ||
      old.gammaMode != gammaMode ||
      old.gammaAlpha != gammaAlpha;
}

/// Dims everything outside the crop rectangle and, while the crop tool is
/// open, draws the border, rule-of-thirds grid and corner/edge handles.
/// Not part of the exported image (it sits outside the RepaintBoundary).
class CropPainter extends CustomPainter {
  final Rect crop; // normalized
  final bool showHandles;
  final double handle; // handle length in stage pixels

  const CropPainter({
    required this.crop,
    required this.showHandles,
    required this.handle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTRB(
      crop.left * size.width,
      crop.top * size.height,
      crop.right * size.width,
      crop.bottom * size.height,
    );

    // dim outside
    final dim = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(r);
    canvas.drawPath(dim, Paint()..color = const Color(0x99000000));

    if (!showHandles) return;

    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = handle * 0.12;
    canvas.drawRect(r, line);

    // thirds
    final thin = Paint()
      ..color = Colors.white54
      ..style = PaintingStyle.stroke
      ..strokeWidth = handle * 0.07;
    for (var i = 1; i < 3; i++) {
      final x = r.left + r.width * i / 3;
      final y = r.top + r.height * i / 3;
      canvas.drawLine(Offset(x, r.top), Offset(x, r.bottom), thin);
      canvas.drawLine(Offset(r.left, y), Offset(r.right, y), thin);
    }

    // corner handles (thick L shapes)
    final corner = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = handle * 0.28
      ..strokeCap = StrokeCap.square;
    final len = handle * 1.1;
    void l(Offset c, double dx, double dy) {
      canvas.drawLine(c, c + Offset(dx * len, 0), corner);
      canvas.drawLine(c, c + Offset(0, dy * len), corner);
    }

    l(r.topLeft, 1, 1);
    l(r.topRight, -1, 1);
    l(r.bottomLeft, 1, -1);
    l(r.bottomRight, -1, -1);

    // edge handles (short bars)
    final edge = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = handle * 0.28
      ..strokeCap = StrokeCap.round;
    final e = handle * 0.7;
    canvas.drawLine(Offset(r.center.dx - e, r.top), Offset(r.center.dx + e, r.top), edge);
    canvas.drawLine(Offset(r.center.dx - e, r.bottom), Offset(r.center.dx + e, r.bottom), edge);
    canvas.drawLine(Offset(r.left, r.center.dy - e), Offset(r.left, r.center.dy + e), edge);
    canvas.drawLine(Offset(r.right, r.center.dy - e), Offset(r.right, r.center.dy + e), edge);
  }

  @override
  bool shouldRepaint(CropPainter old) =>
      old.crop != crop ||
      old.showHandles != showHandles ||
      old.handle != handle;
}
