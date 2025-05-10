import 'package:flutter/material.dart';

class RecurringReminders {
  final int? id;
  final int taskId;
  final String? repeatType;
  final DateTime? reminderDay;
  final List<dynamic>? reminderDays;
  final TimeOfDay? reminderTime;

  RecurringReminders({
    this.id,
    required this.taskId,
    required this.repeatType,
    this.reminderDay,
    this.reminderDays,
    required this.reminderTime,
  });

  Map<String, dynamic> toMap({bool includeId = false}) {
    final map = {
      'task_id': taskId,
      'repeat_type': repeatType,
      'reminder_day': reminderDay?.millisecondsSinceEpoch,
      'reminder_days': reminderDays?.join(','),
      'reminder_time': '${reminderTime!.hour}:${reminderTime!.minute}',
    };
    if (includeId && id != null) {
      map['id'] = id; // Thêm ID nếu cần
    }
    return map;
  }

  @override
  String toString() {
    return 'RecurringReminders{id: $id, taskId: $taskId, repeatType: $repeatType, reminderDay: $reminderDay, reminderDays: $reminderDays, reminderTime: $reminderTime}';
  }

  factory RecurringReminders.fromMap(Map<String, dynamic> map) {
    return RecurringReminders(
      id: map['id'],
      taskId: map['task_id'],
      repeatType: map['repeat_type'],
      reminderDay:
          map['reminder_day'] != null
              ? DateTime.fromMillisecondsSinceEpoch(map['reminder_day'])
              : null,
      reminderDays:
          map["reminder_days"] != null
              ? map['reminder_days']
                  .split(',')
                  .map((e) => int.parse(e) ?? 0)
                  .toList()
              : null,
      reminderTime: TimeOfDay(
        hour: int.parse(map['reminder_time'].split(':')[0]),
        minute: int.parse(map['reminder_time'].split(':')[1]),
      ),
    );
  }
}
