import '../../../index.dart';

class CurvedLinePainter extends CustomPainter {
  final double customWidgetHeight;
  final Color color;
  final double strokeWidth;

  CurvedLinePainter({
    required this.strokeWidth,
    required this.color,
    required this.customWidgetHeight,
  });
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Định nghĩa ba điểm A, B, C
    // // A: góc trên–trái (0,customWidgetHeight)
    // final Offset A = Offset(0, customWidgetHeight);
    // // B: góc vuông, nằm ở dưới cùng bên trái (0, 0)
    // final Offset B = Offset(0, 0);
    // // C: nằm ở dưới cùng bên phải (customWidgetHeight, 0)
    // final Offset C = Offset(
    //   customWidgetHeight,
    //   0,
    // );
    // // chỉ đúng khi mà xét theo bên ngoài còn trong flutter A thì ở trên đầu sẽ là (0,0)
    //

    // A: góc trên–trái (0,customWidgetHeight)
    final Offset A = Offset(0, 0);
    // B: góc vuông, nằm ở dưới cùng bên trái (0, 0)
    final Offset B = Offset(0, customWidgetHeight);
    // C: nằm ở dưới cùng bên phải (customWidgetHeight, 0)
    final Offset C = Offset(customWidgetHeight, customWidgetHeight);

    // 2. Tính điểm giữa của mỗi cạnh
    // M1: giữa AB
    final Offset M1 = Offset((A.dx + B.dx) / 2, (A.dy + B.dy) / 2);
    // M2: giữa BC
    final Offset M2 = Offset((B.dx + C.dx) / 2, (B.dy + C.dy) / 2);

    // 3. Tạo Paint để vẽ đường viền
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth;

    // 4. Xây dựng Path

    final path =
        Path()
          // Bắt đầu từ A
          ..moveTo(A.dx, A.dy)
          ..lineTo(M1.dx / 2, M1.dy / 2)
          // Vẽ thẳng đến M1
          // Vẽ quadratic Bézier từ M1 → M2, với control point tại B
          ..quadraticBezierTo(
            B.dx / 2, // controlX = B.x
            B.dy, // controlY = B.y
            C.dx / 2, // endX     = M2.x
            C.dy, // endY     = M2.y
          );
    // 5. Vẽ path lên canvas
    canvas.drawPath(path, paint);

    // // (Tùy chọn) đánh dấu các điểm để dễ nhìn
    // final labelPaint = Paint()..color = Colors.red;
    // for (var p in [A, M1, B, M2, C]) {
    //   canvas.drawCircle(p, 3, labelPaint);
    // }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
