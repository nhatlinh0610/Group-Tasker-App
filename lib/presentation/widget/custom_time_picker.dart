import 'package:flutter/cupertino.dart';

import '../../index.dart';

class CustomTimePicker extends StatefulWidget {
  final TimeOfDay? initialTime;
  final Function(TimeOfDay) onTimeSelected;
  final String title;
  final bool is24HourFormat;

  const CustomTimePicker({
    Key? key,
    this.initialTime,
    required this.onTimeSelected,
    this.title = 'Chọn giờ',
    this.is24HourFormat = true,
  }) : super(key: key);

  @override
  State<CustomTimePicker> createState() => _CustomTimePickerState();
}

class _CustomTimePickerState extends State<CustomTimePicker> {
  late TimeOfDay selectedTime;
  late FixedExtentScrollController hourController;
  late FixedExtentScrollController minuteController;
  late FixedExtentScrollController periodController;

  final List<String> periods = ['SA', 'CH']; // Sáng, Chiều

  @override
  void initState() {
    super.initState();
    selectedTime = widget.initialTime ?? TimeOfDay.now();

    if (widget.is24HourFormat) {
      hourController = FixedExtentScrollController(initialItem: selectedTime.hour);
      minuteController = FixedExtentScrollController(initialItem: selectedTime.minute);
      periodController = FixedExtentScrollController(initialItem: 0);
    } else {
      final hour12 = selectedTime.hourOfPeriod == 0 ? 12 : selectedTime.hourOfPeriod;
      hourController = FixedExtentScrollController(initialItem: hour12 - 1);
      minuteController = FixedExtentScrollController(initialItem: selectedTime.minute);
      periodController = FixedExtentScrollController(
        initialItem: selectedTime.period == DayPeriod.am ? 0 : 1,
      );
    }
  }

  @override
  void dispose() {
    hourController.dispose();
    minuteController.dispose();
    periodController.dispose();
    super.dispose();
  }

  void _updateSelectedTime() {
    if (widget.is24HourFormat) {
      final hour = hourController.selectedItem;
      final minute = minuteController.selectedItem;
      setState(() {
        selectedTime = TimeOfDay(hour: hour, minute: minute);
      });
    } else {
      final hour12 = hourController.selectedItem + 1;
      final minute = minuteController.selectedItem;
      final period = periodController.selectedItem == 0 ? DayPeriod.am : DayPeriod.pm;

      int hour24;
      if (period == DayPeriod.am) {
        hour24 = hour12 == 12 ? 0 : hour12;
      } else {
        hour24 = hour12 == 12 ? 12 : hour12 + 12;
      }

      setState(() {
        selectedTime = TimeOfDay(hour: hour24, minute: minute);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ThemeHelper.isDarkMode(context);

    // Định nghĩa màu sắc theo theme
    final backgroundColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    final handleBarColor = isDarkMode ? Colors.grey.shade600 : Colors.grey.shade300;
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final cancelTextColor = isDarkMode ? Colors.grey.shade400 : Colors.grey;
    final confirmTextColor = isDarkMode ? Colors.blue.shade300 : Colors.blue;
    final dividerColor = isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300;
    final pickerBackgroundColor = isDarkMode ? const Color(0xFF2C2C2C) : Colors.grey.shade50;
    final pickerBorderColor = isDarkMode ? Colors.grey.shade600 : Colors.grey.shade200;

    // Gradient cho selected time display
    final gradientColors =
        isDarkMode
            ? [Colors.green.shade600, Colors.green.shade800]
            : [Colors.green.shade400, Colors.green.shade600];

    return Container(
      height: 320,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: handleBarColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Hủy', style: TextStyle(fontSize: 16, color: cancelTextColor)),
                ),
                Text(
                  widget.title,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textColor),
                ),
                TextButton(
                  onPressed: () {
                    widget.onTimeSelected(selectedTime);
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Chọn',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: confirmTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: dividerColor),

          // Selected time display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _formatSelectedTime(selectedTime),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Horizontal Time Picker
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: pickerBackgroundColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: pickerBorderColor),
              ),
              child: Row(
                children: [
                  // Hour picker
                  Expanded(
                    flex: 2,
                    child: CupertinoPicker(
                      scrollController: hourController,
                      itemExtent: 40,
                      onSelectedItemChanged: (index) {
                        _updateSelectedTime();
                      },
                      children:
                          widget.is24HourFormat
                              ? List.generate(24, (index) {
                                return Center(
                                  child: Text(
                                    index.toString().padLeft(2, '0'),
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                      color: textColor,
                                    ),
                                  ),
                                );
                              })
                              : List.generate(12, (index) {
                                final hour = index + 1;
                                return Center(
                                  child: Text(
                                    hour.toString().padLeft(2, '0'),
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                      color: textColor,
                                    ),
                                  ),
                                );
                              }),
                    ),
                  ),

                  // Separator
                  Container(width: 1, height: 100, color: dividerColor),

                  // Minute picker
                  Expanded(
                    flex: 2,
                    child: CupertinoPicker(
                      scrollController: minuteController,
                      itemExtent: 40,
                      onSelectedItemChanged: (index) {
                        _updateSelectedTime();
                      },
                      children: List.generate(60, (index) {
                        return Center(
                          child: Text(
                            index.toString().padLeft(2, '0'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: textColor,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  // AM/PM picker (chỉ hiển thị khi không phải 24h format)
                  if (!widget.is24HourFormat) ...[
                    Container(width: 1, height: 100, color: dividerColor),
                    Expanded(
                      flex: 2,
                      child: CupertinoPicker(
                        scrollController: periodController,
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          _updateSelectedTime();
                        },
                        children:
                            periods.map((period) {
                              return Center(
                                child: Text(
                                  period,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: textColor,
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  String _formatSelectedTime(TimeOfDay time) {
    if (widget.is24HourFormat) {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    } else {
      final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
      final period = time.period == DayPeriod.am ? 'SA' : 'CH';
      return '${hour12.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} $period';
    }
  }
}

// Cách sử dụng:
// showModalBottomSheet(
//   context: context,
//   backgroundColor: Colors.transparent,
//   builder: (context) => CustomTimePicker(
//     initialTime: TimeOfDay.now(),
//     title: 'Chọn giờ',
//     is24HourFormat: true, // hoặc false cho định dạng 12 giờ
//     onTimeSelected: (selectedTime) {
//       print('Giờ đã chọn: ${selectedTime.format(context)}');
//     },
//   ),
// );

// showModalBottomSheet(
//   context: context,
//   backgroundColor: Colors.transparent,
//   builder: (context) => CustomDatePicker(
//     initialDate: DateTime.now(),
//     title: 'Chọn ngày',
//     onDateSelected: (selectedDate) {
//       print('Ngày đã chọn: $selectedDate');
//     },
//   ),
// );
