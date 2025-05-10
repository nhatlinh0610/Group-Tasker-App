import '../../../index.dart';

class DateTimeUtils {
  Future<DateTime?> selectDueDate(
    BuildContext context, {
    DateTime? selectedDueDate,
  }) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      return selectedDueDate = pickedDate;
    }
    return null;
  }
}
