import 'package:intl/intl.dart';

import '../../../../index.dart';

class InfoTab extends StatefulWidget {
  final TextEditingController descriptionController;
  final Function(DateTime) onDeadlineChanged;
  final DateTime initDate;

  const InfoTab({
    super.key,
    required this.descriptionController,
    required this.onDeadlineChanged,
    required this.initDate,
  });

  @override
  State<InfoTab> createState() => _InfoTabState();
}

class _InfoTabState extends State<InfoTab> {
  late DateTime _deadline;
  late TimeOfDay _timeOfDay;
  late DateTime _selectedDate;
  static const int nameMaxLength = 100;
  static const int descriptionMaxLength = 200;

  @override
  void initState() {
    super.initState();
    _initializeDateTime();
  }

  void _initializeDateTime() {
    _deadline = widget.initDate;
    _timeOfDay = TimeOfDay.fromDateTime(_deadline);
    _selectedDate = _deadline;
  }

  void _showDatePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => CustomDatePicker(initialDate: _selectedDate, onDateSelected: _onDateSelected),
    );
  }

  void _showTimePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => CustomTimePicker(initialTime: _timeOfDay, onTimeSelected: _onTimeSelected),
    );
  }

  void _onDateSelected(DateTime selectedDate) {
    if (!mounted) return;

    setState(() {
      _selectedDate = selectedDate;
      // Giữ nguyên giờ phút hiện tại, chỉ thay đổi ngày tháng năm
      _deadline = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        _deadline.hour, // Giữ giờ cũ
        _deadline.minute, // Giữ phút cũ
      );
      // Cập nhật lại _timeOfDay để đồng bộ
      _timeOfDay = TimeOfDay.fromDateTime(_deadline);
    });

    widget.onDeadlineChanged(_deadline);
  }

  void _onTimeSelected(TimeOfDay selectedTime) {
    if (!mounted) return;

    setState(() {
      _timeOfDay = selectedTime;
      // Giữ nguyên ngày tháng năm hiện tại, chỉ thay đổi giờ phút
      _deadline = DateTime(
        _deadline.year, // Giữ năm cũ
        _deadline.month, // Giữ tháng cũ
        _deadline.day, // Giữ ngày cũ
        selectedTime.hour,
        selectedTime.minute,
      );
      // Cập nhật lại _selectedDate để đồng bộ
      _selectedDate = DateTime(_deadline.year, _deadline.month, _deadline.day);
    });

    widget.onDeadlineChanged(_deadline);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: kPaddingAll16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Description Input
          _buildInputField(
            controller: widget.descriptionController,
            hintText: 'Mô tả chi tiết nhiệm vụ...',
            icon: Icons.description_outlined,
            maxLength: descriptionMaxLength,
            maxLines: 3,
          ),

          const SizedBox(height: 24),

          // Deadline Section
          _buildDeadlineSection(),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required int maxLength,
    required int maxLines,
  }) {
    return TextField(
      controller: controller,
      maxLength: maxLength,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
      decoration: InputDecoration(
        isDense: true,
        hintText: hintText,
        hintStyle: const TextStyle(color: kWhiteOpacity50, fontSize: 14),
        prefixIcon: Icon(icon, color: kWhiteOpacity60, size: 20),
        counterText: '',
      ),
    );
  }

  Widget _buildDeadlineSection() {
    return Container(
      padding: kPaddingAll16,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kBorderRadiusLarge),
        border: Border.fromBorderSide(BorderSide(color: kWhiteOpacity20, width: 1)),
      ),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.schedule_rounded, color: kWhiteOpacity70, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Hạn hoàn thành',
                style: TextStyle(fontSize: 14, color: kWhiteOpacity70, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Date and Time Selectors
          Row(
            children: [
              Expanded(
                child: _buildDateTimeButton(
                  icon: Icons.calendar_today_rounded,
                  iconColor: Colors.orange,
                  value: DateFormat('dd/MM/yyyy').format(_deadline),
                  onTap: _showDatePicker,
                ),
              ),
              const SizedBox(width: 12),
              // Time Selector
              Expanded(
                child: _buildDateTimeButton(
                  icon: Icons.access_time_rounded,
                  iconColor: Colors.green,
                  value: _timeOfDay.format(context),
                  onTap: _showTimePicker,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimeButton({
    required IconData icon,
    required Color iconColor,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: kPaddingSymmetricH8V4,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(kBorderRadiusLarge), color: kWhiteOpacity05),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 12),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
