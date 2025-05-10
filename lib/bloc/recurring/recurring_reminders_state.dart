import '../../../index.dart';

class RecurringRemindersState extends Equatable {
  final RecurringReminders? recurring;
  final bool? isLoading;
  final String? error;

  const RecurringRemindersState({
    required this.recurring,
    this.isLoading = false,
    this.error,
  });

  @override
  String toString() {
    return 'RecurringRemindersState{recurring: $recurring, isLoading: $isLoading, error: $error}';
  }

  RecurringRemindersState copyWith({
    RecurringReminders? recurring,
    bool? isLoading,
    String? error,
  }) {
    return RecurringRemindersState(
      recurring: recurring ?? this.recurring,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [recurring, isLoading, error];
}
