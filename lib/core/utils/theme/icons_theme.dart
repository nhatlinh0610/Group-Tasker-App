import '../../../index.dart';

Widget iconBack(BuildContext context, {double size = 24, bool withRound = true}) {
  return GestureDetector(
    onTap: () {
      closeScreen(context);
    },
    child:
        withRound
            ? Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.arrow_back, size: size), // Sửa lại để dùng biến icon và size
            )
            : Icon(Icons.arrow_back, size: size),
  );
}

Widget roundIcon(
  BuildContext context,
  IconData icon,
  VoidCallback onTap, {
  double size = 24,
  bool withRound = true,
}) {
  return GestureDetector(
    onTap: onTap,
    child:
        withRound
            ? Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: size), // Sửa lại để dùng biến icon và size
            )
            : Icon(icon, size: size),
  );
}
