import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

// Bottom Sheet Style iOS Date Picker với layout ngang
class IOSDatePickerBottomSheet extends StatefulWidget {
  final DateTime? initialDate;
  final Function(DateTime) onDateSelected;
  final String title;

  const IOSDatePickerBottomSheet({
    Key? key,
    this.initialDate,
    required this.onDateSelected,
    this.title = 'Chọn ngày',
  }) : super(key: key);

  @override
  State<IOSDatePickerBottomSheet> createState() => _IOSDatePickerBottomSheetState();
}

class _IOSDatePickerBottomSheetState extends State<IOSDatePickerBottomSheet> {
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
    return Container(
      height: 320,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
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
                  child: const Text('Hủy', style: TextStyle(fontSize: 16, color: Colors.grey)),
                ),
                Text(
                  widget.title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                TextButton(
                  onPressed: () {
                    widget.onDateSelected(selectedDate);
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Chọn',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.blue),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Selected date display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.blue.shade600],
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
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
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
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                          ),
                        );
                      }),
                    ),
                  ),

                  // Separator
                  Container(width: 1, height: 100, color: Colors.grey.shade300),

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
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                              ),
                            );
                          }).toList(),
                    ),
                  ),

                  // Separator
                  Container(width: 1, height: 100, color: Colors.grey.shade300),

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
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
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

// Input Field với iOS Date Picker Bottom Sheet
class IOSDatePickerField extends StatefulWidget {
  final String label;
  final String? hintText;
  final DateTime? initialDate;
  final Function(DateTime) onDateSelected;
  final IconData? prefixIcon;

  const IOSDatePickerField({
    Key? key,
    required this.label,
    this.hintText,
    this.initialDate,
    required this.onDateSelected,
    this.prefixIcon,
  }) : super(key: key);

  @override
  State<IOSDatePickerField> createState() => _IOSDatePickerFieldState();
}

class _IOSDatePickerFieldState extends State<IOSDatePickerField> {
  DateTime? selectedDate;
  TextEditingController controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate;
    if (selectedDate != null) {
      controller.text = _formatDate(selectedDate!);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _showDatePicker,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300, width: 1.5),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                if (widget.prefixIcon != null) ...[
                  Icon(widget.prefixIcon, color: Colors.blue.shade600, size: 22),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    controller.text.isEmpty ? (widget.hintText ?? 'Chọn ngày') : controller.text,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: controller.text.isEmpty ? Colors.grey.shade500 : Colors.black87,
                    ),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600, size: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showDatePicker() {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => IOSDatePickerBottomSheet(
            initialDate: selectedDate ?? DateTime.now(),
            title: widget.label,
            onDateSelected: (date) {
              setState(() {
                selectedDate = date;
                controller.text = _formatDate(date);
              });
              widget.onDateSelected(date);
            },
          ),
    );
  }
}
