import 'package:intl/intl.dart';

import '../../../index.dart';

class AddPhaseDialog extends StatefulWidget {
  final Function(Phase) onPhaseAdded;
  final int nextOrderIndex;

  const AddPhaseDialog({super.key, required this.onPhaseAdded, required this.nextOrderIndex});

  @override
  State<AddPhaseDialog> createState() => _AddPhaseDialogState();
}

class _AddPhaseDialogState extends State<AddPhaseDialog> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  // Design elements
  final double borderRadius = 24.0;
  final double cardElevation = 12.0;
  DateTime? _startDate;
  DateTime? _endDate;
  final int maxLength = 50;
  String? errorText;
  @override
  void initState() {
    super.initState();
    _startDate = DateTime.now();
    _endDate = DateTime.now().add(const Duration(days: 30));
    _startDateController.text = DateFormat('dd/MM/yyyy').format(_startDate!);
    _endDateController.text = DateFormat('dd/MM/yyyy').format(_endDate!);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => CustomDatePicker(
            initialDate: isStartDate ? _startDate : _endDate,
            title: isStartDate ? 'Chọn ngày bắt đầu' : 'Chọn ngày kết thúc',
            onDateSelected: (date) {
              setState(() {
                if (isStartDate) {
                  _startDate = date;
                  _startDateController.text = _formatDate(date);

                  // Tự động chỉnh ngày kết thúc nếu nhỏ hơn ngày bắt đầu
                  if (_endDate != null && _endDate!.isBefore(_startDate!)) {
                    _endDate = _startDate!.add(const Duration(days: 7));
                    _endDateController.text = _formatDate(_endDate!);
                  }
                } else {
                  _endDate = date;
                  _endDateController.text = _formatDate(date);
                }
              });
            },
          ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Tạo ID ngẫu nhiên
      final String id = DateTime.now().millisecondsSinceEpoch.toString();
      // Tạo đối tượng Phase mới
      final Phase newPhase = Phase(
        id: id,
        name: _nameController.text,
        startDate: _startDate!,
        endDate: _endDate!,
        orderIndex: widget.nextOrderIndex,
        status: TaskStatus.inProgress,
      );
      // Gọi callback để thêm giai đoạn mới
      widget.onPhaseAdded(newPhase);
      Navigator.of(context).pop();
    }
  }

  InputDecoration _getInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: accentColor),
      labelStyle: TextStyle(fontSize: Icons.flag == icon ? 20 : 12, color: Colors.white),
      counterStyle: TextStyle(color: _nameController.text.length > maxLength ? Colors.red : null),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 650),
        decoration: BoxDecoration(gradient: AppGradients.dialog, borderRadius: BorderRadius.circular(borderRadius)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Icon(Icons.task_alt, color: accentColor, size: 28),
                        const SizedBox(width: 16),
                        Text(
                          'Thêm giai đoạn mới',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _nameController,
                          builder: (context, value, child) {
                            return TextField(
                              controller: _nameController,
                              maxLength: maxLength,
                              style: TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Tên giai đoạn',
                                hintStyle: TextStyle(color: Colors.white),
                                filled: true,
                                prefixIcon: Icon(Icons.flag, color: accentColor),
                                counterStyle: TextStyle(
                                  color: value.text.length == maxLength ? Colors.red : Colors.grey,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                style: TextStyle(fontSize: 12, color: Colors.white),
                                controller: _startDateController,
                                decoration: _getInputDecoration('Bắt đầu', Icons.calendar_today),
                                readOnly: true,
                                onTap: () => _selectDate(context, true),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Chọn ngày bắt đầu';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                style: TextStyle(fontSize: 12, color: Colors.white),
                                controller: _endDateController,
                                decoration: _getInputDecoration('Kết thúc', Icons.event),
                                readOnly: true,
                                onTap: () => _selectDate(context, false),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Chọn ngày kết thúc';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Navigation buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white70,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius / 2)),
                          ),
                          child: const Text('Hủy'),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed: _submitForm,
                          icon: const Icon(Icons.check),
                          label: const Text('Thêm giai đoạn'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
