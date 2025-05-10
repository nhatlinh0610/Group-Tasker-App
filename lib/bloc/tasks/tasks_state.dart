import '../../../index.dart';

class TasksState extends Equatable {
  final List<Tasks> tasks;
  final bool? isLoading;
  final String? error;
  final Map<int, bool> selectedTasks;
  final List<String> image_urls;

  TasksState({
    this.image_urls = const ['assets/1.png', 'assets/2.jpg'],
    required this.tasks,
    this.isLoading = false,
    this.error,
    Map<int, bool>? selectedTasks,
  }) : selectedTasks = selectedTasks ?? {};

  TasksState copyWith({
    List<Tasks>? tasks,
    bool? isLoading,
    String? error,
    Map<int, bool>? selectedTasks,
  }) {
    return TasksState(
      tasks: tasks ?? this.tasks,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      selectedTasks: selectedTasks ?? this.selectedTasks,
      image_urls: this.image_urls,
    );
  }

  TasksState toggleTaskSelection(int id) {
    final newSelectedTasks = Map<int, bool>.from(selectedTasks);
    newSelectedTasks[id] = !(selectedTasks[id] ?? false);
    return copyWith(selectedTasks: newSelectedTasks);
  }

  bool get isAllSelected {
    if (tasks.isEmpty) return false;
    return tasks.every((task) => selectedTasks[task.id] ?? false);
  }

  TasksState setAllSelected(bool value) {
    final newSelectedTasks = Map<int, bool>.from(selectedTasks);
    tasks.forEach((task) {
      if (task.id != null) {
        newSelectedTasks[task.id!] = value;
      }
    });
    return copyWith(selectedTasks: newSelectedTasks);
  }

  @override
  List<Object?> get props => [tasks, isLoading, error, selectedTasks];
}
