import 'package:flutter/material.dart';

class TaskDetailHelpers {
  // Tính toán số ngày còn lại từ deadline
  static int calculateDaysLeft(DateTime deadline) {
    final today = DateTime.now();
    return DateTime(
      deadline.year,
      deadline.month,
      deadline.day,
    ).difference(DateTime(today.year, today.month, today.day)).inDays;
  }

  // Format ngày tháng
  static String formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

  // Lấy màu theo tiến độ
  static Color getProgressColor(double progress) {
    if (progress < 30) return const Color(0xFFD12030);
    if (progress < 70) return const Color(0xFFE6A23C);
    return const Color(0xFF2ECC71);
  }

  // Lấy màu theo deadline
  static Color getDeadlineColor(int daysLeft) {
    if (daysLeft < 0) return const Color(0xFFD12030);
    if (daysLeft <= 3) return const Color(0xFFE6A23C);
    return const Color(0xFF2ECC71);
  }

  // Lấy text mô tả deadline
  static String getDeadlineText(int daysLeft) {
    if (daysLeft < 0) return 'Quá hạn ${-daysLeft} ngày';
    if (daysLeft == 0) return 'Đến hạn hôm nay';
    return 'Còn $daysLeft ngày';
  }

  // Validate input text
  static bool isValidTaskDescription(String description) {
    return description.trim().isNotEmpty;
  }

  // Tính tổng tiến độ từ danh sách task
  static double calculateTotalProgress(List<dynamic> tasks) {
    if (tasks.isEmpty) return 0.0;

    final totalProgress = tasks.fold<int>(0, (sum, task) => sum + (task.progress as int));
    return totalProgress / tasks.length;
  }

  // Lọc assignment theo task ID
  static List<dynamic> getAssignmentsForTask(List<dynamic> assignments, String taskId) {
    return assignments.where((a) => a.taskId == taskId).toList();
  }

  // Lấy staff được assign cho task
  static List<dynamic> getStaffForTask(List<dynamic> staff, List<dynamic> assignments, String taskId) {
    final taskAssignments = getAssignmentsForTask(assignments, taskId);
    return staff.where((staff) => taskAssignments.any((a) => a.memberId == staff.id)).toList();
  }

  // Kiểm tra task có quá hạn không
  static bool isTaskOverdue(DateTime deadline) {
    return calculateDaysLeft(deadline) < 0;
  }

  // Kiểm tra task sắp đến hạn (trong vòng 3 ngày)
  static bool isTaskDueSoon(DateTime deadline) {
    final daysLeft = calculateDaysLeft(deadline);
    return daysLeft >= 0 && daysLeft <= 3;
  }

  // Lấy độ ưu tiên task dựa trên deadline và tiến độ
  static int getTaskPriority(DateTime deadline, int progress) {
    final daysLeft = calculateDaysLeft(deadline);

    // Task quá hạn: ưu tiên cao nhất
    if (daysLeft < 0) return 1;

    // Task sắp đến hạn và tiến độ thấp: ưu tiên cao
    if (daysLeft <= 3 && progress < 50) return 2;

    // Task sắp đến hạn: ưu tiên trung bình
    if (daysLeft <= 7) return 3;

    // Task bình thường
    return 4;
  }

  // Sắp xếp task theo độ ưu tiên
  static List<T> sortTasksByPriority<T>(List<T> tasks, DateTime Function(T) getDeadline, int Function(T) getProgress) {
    final sortedTasks = List<T>.from(tasks);
    sortedTasks.sort((a, b) {
      final priorityA = getTaskPriority(getDeadline(a), getProgress(a));
      final priorityB = getTaskPriority(getDeadline(b), getProgress(b));
      return priorityA.compareTo(priorityB);
    });
    return sortedTasks;
  }

  // Lấy icon status dựa trên tiến độ
  static IconData getProgressIcon(int progress) {
    if (progress == 0) return Icons.radio_button_unchecked;
    if (progress < 50) return Icons.schedule;
    if (progress < 100) return Icons.update;
    return Icons.check_circle;
  }

  // Lấy text status dựa trên tiến độ
  static String getProgressStatusText(int progress) {
    if (progress == 0) return 'Chưa bắt đầu';
    if (progress < 50) return 'Đang thực hiện';
    if (progress < 100) return 'Gần hoàn thành';
    return 'Hoàn thành';
  }

  // Tính phần trăm hoàn thành của phase
  static double calculatePhaseCompletion(List<dynamic> tasks) {
    if (tasks.isEmpty) return 0.0;

    final completedTasks = tasks.where((task) => task.progress == 100).length;
    return (completedTasks / tasks.length) * 100;
  }

  // Lấy màu cho phase dựa trên completion rate
  static Color getPhaseCompletionColor(double completionRate) {
    if (completionRate == 0) return Colors.grey;
    if (completionRate < 25) return const Color(0xFFD12030);
    if (completionRate < 50) return const Color(0xFFE6A23C);
    if (completionRate < 75) return const Color(0xFF3498DB);
    if (completionRate < 100) return const Color(0xFF2ECC71);
    return const Color(0xFF27AE60);
  }

  // Format thời gian còn lại dạng readable
  static String formatTimeRemaining(DateTime deadline) {
    final daysLeft = calculateDaysLeft(deadline);

    if (daysLeft < 0) {
      return 'Quá hạn ${-daysLeft} ngày';
    } else if (daysLeft == 0) {
      return 'Đến hạn hôm nay';
    } else if (daysLeft == 1) {
      return 'Còn 1 ngày';
    } else if (daysLeft <= 7) {
      return 'Còn $daysLeft ngày';
    } else if (daysLeft <= 30) {
      final weeks = (daysLeft / 7).floor();
      final remainingDays = daysLeft % 7;
      if (remainingDays == 0) {
        return 'Còn $weeks tuần';
      }
      return 'Còn $weeks tuần $remainingDays ngày';
    } else {
      final months = (daysLeft / 30).floor();
      final remainingDays = daysLeft % 30;
      if (remainingDays == 0) {
        return 'Còn $months tháng';
      }
      return 'Còn $months tháng $remainingDays ngày';
    }
  }

  // Kiểm tra có cần warning cho task không
  static bool shouldShowWarning(DateTime deadline, int progress) {
    final daysLeft = calculateDaysLeft(deadline);

    // Task quá hạn
    if (daysLeft < 0) return true;

    // Task sắp đến hạn nhưng tiến độ thấp
    if (daysLeft <= 3 && progress < 70) return true;

    // Task gần deadline nhưng chưa bắt đầu
    if (daysLeft <= 7 && progress == 0) return true;

    return false;
  }

  // Tạo summary text cho task
  static String getTaskSummary(String description, DateTime deadline, int progress) {
    final timeText = formatTimeRemaining(deadline);
    final statusText = getProgressStatusText(progress);
    return '$description - $statusText ($timeText)';
  }
}
