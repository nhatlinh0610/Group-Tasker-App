import 'package:flutter/material.dart';

class ScannerOverlayPainter extends CustomPainter {
  final double scanArea;
  final bool isDark;

  ScannerOverlayPainter(this.scanArea, this.isDark);

  @override
  void paint(Canvas canvas, Size size) {
    final screenWidth = size.width;
    final screenHeight = size.height;
    final centerX = screenWidth / 2;
    final centerY = screenHeight / 2;
    final left = centerX - scanArea / 2;
    final top = centerY - scanArea / 2;
    final right = centerX + scanArea / 2;
    final bottom = centerY + scanArea / 2;

    final backgroundPath = Path()..addRect(Rect.fromLTWH(0, 0, screenWidth, screenHeight));
    final cutoutPath =
        Path()..addRRect(
          RRect.fromRectAndRadius(Rect.fromLTRB(left, top, right, bottom), Radius.circular(15)),
        );

    final finalPath = Path.combine(PathOperation.difference, backgroundPath, cutoutPath);
    canvas.drawPath(finalPath, Paint()..color = Colors.black.withOpacity(0.6));

    final paint =
        Paint()
          ..color = Colors.blue
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke;

    final cornerLength = 20.0;
    final corners = [
      Path()
        ..moveTo(left, top + cornerLength)
        ..lineTo(left, top)
        ..lineTo(left + cornerLength, top),
      Path()
        ..moveTo(right - cornerLength, top)
        ..lineTo(right, top)
        ..lineTo(right, top + cornerLength),
      Path()
        ..moveTo(left, bottom - cornerLength)
        ..lineTo(left, bottom)
        ..lineTo(left + cornerLength, bottom),
      Path()
        ..moveTo(right - cornerLength, bottom)
        ..lineTo(right, bottom)
        ..lineTo(right, bottom - cornerLength),
    ];

    for (final corner in corners) {
      canvas.drawPath(corner, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
