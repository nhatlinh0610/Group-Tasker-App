import '../../../index.dart';

class RecurringRemindersCubit extends Cubit<RecurringRemindersState> {
  final DatabaseHelper _databaseHelper;

  RecurringRemindersCubit({required DatabaseHelper databaseHelper})
    : _databaseHelper = databaseHelper,
      super(RecurringRemindersState(recurring: null, isLoading: false));

  Future<void> getRecurringReminders(int tasksId) async {
    try {
      emit(state.copyWith(isLoading: true, recurring: null));
      final recurringReminders = await _databaseHelper.getRecurringReminder(
        tasksId,
      );
      print(recurringReminders);
      emit(state.copyWith(isLoading: false, recurring: recurringReminders));
    } catch (e) {
      print('Lỗi khi lấy recurring reminders: $e');
      emit(state.copyWith(error: 'Lỗi getRecurringReminders: ${e.toString()}'));
    }
  }

  Future<void> addRecurringReminder(
    RecurringReminders recurringReminder,
  ) async {
    try {
      emit(state.copyWith(isLoading: true));
      final id = await _databaseHelper.insertRecurringReminder(
        recurringReminder,
      );
      if (id > 0) {
        print('Thêm recurring reminder thành công với ID: $id');
        emit(state.copyWith(isLoading: false, recurring: recurringReminder));
      } else {
        emit(state.copyWith(error: 'Thêm recurring reminder không thành công'));
      }
    } catch (e) {
      print('Lỗi khi thêm recurring reminder: $e');
      emit(state.copyWith(error: 'Lỗi addRecurringReminder: ${e.toString()}'));
    }
  }

  Future<void> deleteRecurringReminder(int id) async {
    try {
      emit(state.copyWith(isLoading: true));
      final deleted = await _databaseHelper.deleteRecurringReminder(id);
      if (deleted > 0) {
        emit(state.copyWith(isLoading: false, recurring: null));
        print('Xóa recurring reminder thành công với ID: $id');
      } else {
        emit(
          state.copyWith(
            error: 'Recurring reminder không tồn tại hoặc đã bị xóa',
          ),
        );
      }
    } catch (e) {
      print('Lỗi khi xóa recurring reminder: $e');
      emit(
        state.copyWith(error: 'Lỗi deleteRecurringReminder: ${e.toString()}'),
      );
      throw Expando('Lỗi deleteRecurringReminder: ${e.toString()}');
    }
  }
}
