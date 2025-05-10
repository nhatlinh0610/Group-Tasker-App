import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo/bloc/recurring/recurring_reminders_state.dart';
import 'package:todo/data/models/recurring_reminders.dart';

import '../../../bloc/recurring/recurring_reminders_cubit.dart';

class ReminderDialog extends StatefulWidget {
  final int taskId;

  const ReminderDialog({super.key, required this.taskId});

  @override
  State<ReminderDialog> createState() => _ReminderDialogState();
}

class _ReminderDialogState extends State<ReminderDialog> {
  static const List<String> dayOfWeek = [
    'T2',
    'T3',
    'T4',
    'T5',
    'T6',
    'T7',
    'CN',
  ];
  late RecurringReminders recurringReminders;
  bool _isDataLoaded = false;
  String? selectedReminderType;
  List<bool> selectedDays = List.filled(7, false);
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  final dateController = TextEditingController();
  final timeController = TextEditingController();

  Widget _buildTimePicker() {
    return TextField(
      controller: timeController,
      decoration: const InputDecoration(
        labelText: 'Giờ (HH:MM)',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        suffixIcon: Icon(Icons.access_time),
      ),
      readOnly: true,
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
        );
        if (picked != null) {
          setState(() {
            selectedTime = picked;
            timeController.text = picked.format(context);
          });
        }
      },
    );
  }

  @override
  void initState() {
    super.initState();
    recurringReminders = RecurringReminders(
      taskId: widget.taskId,
      repeatType: '',
      reminderDay: null,
      reminderDays: null,
      reminderTime: TimeOfDay.now(),
    );
    loadRecurringReminders();
  }

  void loadRecurringReminders() async {
    await context.read<RecurringRemindersCubit>().getRecurringReminders(
      widget.taskId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecurringRemindersCubit, RecurringRemindersState>(
      builder: (BuildContext context, RecurringRemindersState state) {
        if (state.isLoading == true) {
          return CircularProgressIndicator();
        }
        // Cập nhật UI từ state nếu có dữ liệu
        final recurring = state.recurring;
        if (!_isDataLoaded &&
            recurring != null &&
            recurring.repeatType != null &&
            recurring.taskId == widget.taskId) {
          selectedReminderType = recurring.repeatType;
          selectedDays = List.generate(
            7,
            (index) => recurring.reminderDays?.contains(index + 1) ?? false,
          );
          selectedDate = recurring.reminderDay;
          selectedTime = recurring.reminderTime;
          dateController.text =
              selectedDate != null
                  ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
                  : '';
          timeController.text = selectedTime?.format(context) ?? '';
          _isDataLoaded = true;
        }
        return Dialog(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chọn cách nhắc nhở',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                // Tùy chọn "Hằng Ngày"
                GestureDetector(
                  onTap:
                      () => setState(() {
                        selectedReminderType = 'Hằng Ngày';
                        selectedDate = null; // Reset ngày
                        dateController.clear();
                      }),
                  child: Row(
                    children: [
                      Radio<String>(
                        value: 'Hằng Ngày',
                        groupValue: selectedReminderType,
                        onChanged:
                            (value) => setState(() {
                              selectedReminderType = value;
                            }),
                      ),
                      const Text('Hằng Ngày'),
                    ],
                  ),
                ),
                if (selectedReminderType == 'Hằng Ngày') ...[
                  Wrap(
                    spacing: 8,
                    children: List.generate(
                      7,
                      (index) => FilterChip(
                        showCheckmark: false,
                        label: Text(dayOfWeek[index]),
                        selected: selectedDays[index],
                        onSelected: (selected) {
                          setState(() => selectedDays[index] = selected);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildTimePicker(),
                ],
                // Tùy chọn "Một Ngày"
                GestureDetector(
                  onTap:
                      () => setState(() {
                        selectedReminderType = 'Một Ngày';
                        selectedDays = List.filled(7, false); // Reset
                      }),
                  child: Row(
                    children: [
                      Radio<String>(
                        value: 'Một Ngày',
                        groupValue: selectedReminderType,
                        onChanged:
                            (value) => setState(() {
                              selectedReminderType = value;
                              selectedDays = List.filled(7, false); // Reset
                            }),
                      ),
                      const Text('Một Ngày'),
                    ],
                  ),
                ),
                if (selectedReminderType == 'Một Ngày') ...[
                  TextField(
                    controller: dateController,
                    decoration: const InputDecoration(
                      labelText: 'Ngày (DD/MM/YYYY)',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    readOnly: true,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          selectedDate = picked;
                          dateController.text =
                              '${picked.day}/${picked.month}/${picked.year}';
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  _buildTimePicker(),
                ],
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Hủy'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        if (selectedReminderType == null ||
                            (selectedReminderType == 'Một Ngày' &&
                                selectedDate == null) ||
                            selectedTime == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Vui lòng điền đầy đủ thông tin'),
                            ),
                          );
                          return;
                        }
                        List<int> reminderDays = [];
                        if (selectedReminderType == 'Hằng Ngày' &&
                            reminderDays.isEmpty) {
                          for (int i = 0; i < selectedDays.length; i++) {
                            if (selectedDays[i]) {
                              reminderDays.add(
                                i + 1,
                              ); // Ngày từ 1 (T2) đến 7 (CN)
                            }
                          }
                        }
                        recurringReminders = RecurringReminders(
                          taskId: widget.taskId,
                          repeatType: selectedReminderType!,
                          reminderDay:
                              selectedReminderType == 'Một Ngày'
                                  ? selectedDate
                                  : null,
                          reminderDays:
                              selectedReminderType == 'Hằng Ngày'
                                  ? reminderDays
                                  : null,
                          reminderTime: selectedTime!,
                        );
                        context
                            .read<RecurringRemindersCubit>()
                            .addRecurringReminder(recurringReminders);
                        Navigator.pop(context);
                      },
                      child: const Text('Lưu'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
