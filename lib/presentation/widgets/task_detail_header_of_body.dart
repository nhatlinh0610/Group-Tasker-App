import '../../index.dart';

class TaskDetailHeaderOfBody extends StatelessWidget {
  final int taskCount;
  final bool isDarkMode;
  final IconData icon;
  final String title;
  final VoidCallback? onSubmissionStatusPressed;

  const TaskDetailHeaderOfBody({
    super.key,
    required this.taskCount,
    required this.isDarkMode,
    required this.icon,
    required this.title,
    this.onSubmissionStatusPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey.withAlpha(20) : Colors.white.withAlpha(90),
        borderRadius: borderRadiusGeometry16,
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: kPaddingAll8,
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.blueGrey.withAlpha(30) : const Color(0xFFE3F2FD),
              borderRadius: borderRadiusGeometry16,
            ),
            child: Icon(icon, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),

          if (onSubmissionStatusPressed != null) ...[
            GestureDetector(
              onTap: onSubmissionStatusPressed,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.blue.withAlpha(30) : Colors.blue.withAlpha(20),
                  borderRadius: borderRadiusGeometry16,
                  border: Border.all(color: Colors.blue.withAlpha(50), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.assignment_turned_in, size: 16, color: Colors.blue),
                    const SizedBox(width: 4),
                    Text(
                      'Trạng thái',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: accentColor, borderRadius: borderRadiusGeometry16),
            child: Text(
              '$taskCount',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
