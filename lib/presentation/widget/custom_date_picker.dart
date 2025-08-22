import 'package:flutter/cupertino.dart';

import '../../index.dart';

class CustomDatePicker extends StatefulWidget {
  final DateTime? initialDate;
  final Function(DateTime) onDateSelected;
  final String title;

  const CustomDatePicker({
    super.key,
    this.initialDate,
    required this.onDateSelected,
    this.title = 'Chọn ngày',
  });

  @override
  State<CustomDatePicker> createState() => _CustomDatePickerState();
}

class _CustomDatePickerState extends State<CustomDatePicker> {
  late DateTime selectedDate;
  late FixedExtentScrollController dayController;
  late FixedExtentScrollController monthController;
  late FixedExtentScrollController yearController;

  final List<String> months = [
    'Tháng 1',
    'Tháng 2',
    'Tháng 3',
    'Tháng 4',
    'Tháng 5',
    'Tháng 6',
    'Tháng 7',
    'Tháng 8',
    'Tháng 9',
    'Tháng 10',
    'Tháng 11',
    'Tháng 12',
  ];

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate ?? DateTime.now();

    // Initialize controllers với vị trí hiện tại
    dayController = FixedExtentScrollController(initialItem: selectedDate.day - 1);
    monthController = FixedExtentScrollController(initialItem: selectedDate.month - 1);
    yearController = FixedExtentScrollController(initialItem: selectedDate.year - 1900);
  }

  @override
  void dispose() {
    dayController.dispose();
    monthController.dispose();
    yearController.dispose();
    super.dispose();
  }

  int _getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  void _updateSelectedDate() {
    final year = 1900 + yearController.selectedItem;
    final month = monthController.selectedItem + 1;
    final maxDays = _getDaysInMonth(year, month);
    final day = (dayController.selectedItem + 1).clamp(1, maxDays);

    setState(() {
      selectedDate = DateTime(year, month, day);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ThemeHelper.isDarkMode(context);
    final backgroundColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    final handleBarColor = isDarkMode ? Colors.grey.shade600 : Colors.grey.shade300;
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final cancelTextColor = isDarkMode ? Colors.grey.shade400 : Colors.grey;
    final confirmTextColor = isDarkMode ? Colors.blue.shade300 : Colors.blue;
    final dividerColor = isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300;
    final pickerBackgroundColor = isDarkMode ? const Color(0xFF2C2C2C) : Colors.grey.shade50;
    final pickerBorderColor = isDarkMode ? Colors.grey.shade600 : Colors.grey.shade200;

    // Gradient cho selected date display
    final gradientColors =
        isDarkMode
            ? [Colors.blue.shade600, Colors.blue.shade800]
            : [Colors.blue.shade400, Colors.blue.shade600];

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
                    widget.onDateSelected(selectedDate);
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

          // Selected date display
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
              _formatSelectedDate(selectedDate),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Horizontal Date Picker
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
                  // Day picker
                  Expanded(
                    flex: 2,
                    child: CupertinoPicker(
                      scrollController: dayController,
                      itemExtent: 40,
                      onSelectedItemChanged: (index) {
                        _updateSelectedDate();
                      },
                      children: List.generate(31, (index) {
                        final day = index + 1;
                        return Center(
                          child: Text(
                            day.toString().padLeft(2, '0'),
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

                  // Month picker
                  Expanded(
                    flex: 3,
                    child: CupertinoPicker(
                      scrollController: monthController,
                      itemExtent: 40,
                      onSelectedItemChanged: (index) {
                        _updateSelectedDate();
                      },
                      children:
                          months.map((month) {
                            return Center(
                              child: Text(
                                month,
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

                  // Separator
                  Container(width: 1, height: 100, color: dividerColor),

                  // Year picker
                  Expanded(
                    flex: 2,
                    child: CupertinoPicker(
                      scrollController: yearController,
                      itemExtent: 40,
                      onSelectedItemChanged: (index) {
                        _updateSelectedDate();
                      },
                      children: List.generate(201, (index) {
                        final year = 1900 + index;
                        return Center(
                          child: Text(
                            year.toString(),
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
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  String _formatSelectedDate(DateTime date) {
    final weekdays = ['Chủ nhật', 'Thứ hai', 'Thứ ba', 'Thứ tư', 'Thứ năm', 'Thứ sáu', 'Thứ bảy'];
    final weekday = weekdays[date.weekday % 7];
    return '$weekday, ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

// Cách sử dụng:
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
