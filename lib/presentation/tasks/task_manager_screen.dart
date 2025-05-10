import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo/presentation/tasks/widget/build_task_item.dart';

import '../../bloc/navigation/navigation_cubit.dart';
import '../../bloc/tasks/tasks_cubit.dart';
import '../../bloc/tasks/tasks_state.dart';
import '../taskitem/task_item_screen.dart';
import '../widget/build_context_menu.dart';

class TaskManagerScreen extends StatefulWidget {
  const TaskManagerScreen({Key? key}) : super(key: key);

  @override
  State<TaskManagerScreen> createState() => _TaskManagerScreenState();
}

enum ViewMode { list, grid }

class _TaskManagerScreenState extends State<TaskManagerScreen> {
  ViewMode _currentViewMode = ViewMode.list;
  final List<String> _menuOptions = [
    'Sửa',
    'Chế độ xem',
    'Sắp xếp theo thời gian tạo',
    'Sắp xếp theo thời gian sửa',
  ];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // Load danh sách tasks
  void _loadTasks() {
    context.read<TasksCubit>().loadTasks();
  }

  void _handleCheckboxChanged(int id) {
    context.read<TasksCubit>().selectTasks(id);
    print('ấn _handleCheckboxChange ');
  }

  // Sửa lỗi trong hàm _showViewModeDialog()
  void _showViewModeDialog() {
    showDialog(
      context: context,
      builder:
          (context) => SimpleDialog(
            title: const Text('Chọn chế độ xem'),
            children: [
              SimpleDialogOption(
                onPressed: () {
                  setState(() {
                    _currentViewMode =
                        ViewMode.list; // Sửa: Chuyển sang chế độ List
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã chọn chế độ xem danh sách'),
                    ),
                  );
                },
                child: const Text('Danh sách'),
              ),
              SimpleDialogOption(
                onPressed: () {
                  setState(() {
                    _currentViewMode =
                        ViewMode.grid; // Sửa: Chuyển sang chế độ Grid
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã chọn chế độ xem lưới')),
                  );
                },
                child: const Text('Lưới'),
              ),
            ],
          ),
    );
  }

  // Bổ sung triển khai cho các tùy chọn sắp xếp trong _handleOptionSelected()
  Future<void> _handleOptionSelected(
    BuildContext context,
    String option,
  ) async {
    switch (option) {
      case 'Sửa':
        context.read<NavigationCubit>().toggleFix();
        setState(() {
          if (context.read<NavigationCubit>().state) {
            // context.read<TasksCubit>().selectAllTasks();
          }
        });
        break;
      case 'Chế độ xem':
        _showViewModeDialog();
        break;
      case 'Sắp xếp theo thời gian tạo':
        final sortTasksByCreatedTime = context.read<TasksCubit>().loadTasks();
        break;
      case 'Sắp xếp theo thời gian sửa':
        // Triển khai sắp xếp theo thời gian sửa đổi
        //   context.read<TasksCubit>().sortTasksByModificationTime();
        break;
    }
  }

  // Định nghĩa hàm createRoute nếu chưa có
  Route createRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;
        var tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);
        return SlideTransition(position: offsetAnimation, child: child);
      },
    );
  }

  void selectAllOrClear(bool isAllSelected) {
    if (isAllSelected) {
      context.read<TasksCubit>().unSelectAllTasks();
      print('Bỏ chọn tất cả');
    } else {
      context.read<TasksCubit>().selectAllTasks();
      print('Chọn tất cả');
    }
  }

  List<Widget> _buildNormalAppBarActions() {
    return [
      IconButton(
        icon: const Icon(Icons.more_vert, size: 24),
        onPressed: () {
          final RenderBox button = context.findRenderObject() as RenderBox;
          final menuBuilder = BuildContextMenu(
            options: _menuOptions,
            onSelect: (option) => _handleOptionSelected(context, option),
          );
          menuBuilder.showContextMenu(context, button);
        },
      ),
    ];
  }

  // Xây dựng các actions cho AppBar chế độ sửa
  List<Widget> _buildEditAppBarActions() {
    bool isAllSelected = context.read<TasksCubit>().isAllSelected;

    return [
      TextButton.icon(
        onPressed: () => selectAllOrClear(isAllSelected),
        label: Text(isAllSelected ? 'Bỏ chọn tất cả' : 'Chọn tất cả'),
      ),
    ];
  }

  // Xây dựng AppBar phù hợp với trạng thái hiện tại
  PreferredSizeWidget _buildAppBar(bool isEditMode) {
    return AppBar(
      centerTitle: true,
      title: Text(
        isEditMode ? 'Chọn mục' : 'Quản lý Công việc',
        style: TextStyle(
          fontWeight: isEditMode ? FontWeight.normal : FontWeight.bold,
        ),
      ),
      actions:
          isEditMode ? _buildEditAppBarActions() : _buildNormalAppBarActions(),
      leading:
          isEditMode
              ? TextButton.icon(
                onPressed: () {
                  setState(() {
                    context.read<NavigationCubit>().toggleFix();
                    context.read<TasksCubit>().unSelectAllTasks();
                  });
                },
                label: const Text('Hủy'),
              )
              : null,
    );
  }

  // Xây dựng nội dung chính của màn hình
  Widget _buildContent(TasksState tasksState, bool isEditMode) {
    if (tasksState.isLoading!) {
      return const Center(child: CircularProgressIndicator());
    }

    if (tasksState.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              'Đã xảy ra lỗi: ${tasksState.error}',
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _loadTasks, child: const Text('Thử lại')),
          ],
        ),
      );
    }

    final tasks = tasksState.tasks;
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.task_alt, color: Colors.grey, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Chưa có việc nào được thêm',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  createRoute(TaskItemScreen(isNewTask: true)),
                ).then(
                  (_) => _loadTasks(),
                ); // Tải lại danh sách sau khi quay lại
              },
              icon: const Icon(Icons.add),
              label: const Text('Thêm nhóm mới'),
            ),
          ],
        ),
      );
    }
    if (_currentViewMode == ViewMode.list) {
      return ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (_, int index) {
          final taskItem = tasks[index];
          final bool isCheck = tasksState.selectedTasks[taskItem.id] ?? false;
          return GestureDetector(
            onLongPress: () {
              context.read<NavigationCubit>().toggleFix();
              setState(() {
                if (context.read<NavigationCubit>().state) {
                  context.read<TasksCubit>().unSelectAllTasks();
                }
              });
            },
            child: BuildTaskItem().buildTaskItem(
              ViewMode.list,
              taskItem,
              isCheck,
              isEditMode,
              (_) => _handleCheckboxChanged(taskItem.id!),
            ),
            onTap: () {
              if (!isEditMode) {
                Navigator.push(
                  context,
                  createRoute(TaskItemScreen(tasks: taskItem)),
                ).then(
                  (_) => _loadTasks(),
                ); // Tải lại danh sách sau khi quay lại
              }
            },
          );
        },
      );
    } else {
      return GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // Số cột trong lưới
          crossAxisSpacing: 1, // Khoảng cách ngang giữa các item
          mainAxisSpacing: 1, // Khoảng cách dọc giữa các item
          childAspectRatio: 1, // Tỷ lệ chiều rộng/chiều cao của mỗi item
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        itemCount: tasks.length,
        itemBuilder: (_, int index) {
          final taskItem = tasks[index];
          final bool isCheck = tasksState.selectedTasks[taskItem.id] ?? false;
          return GestureDetector(
            onLongPress: () {
              context.read<NavigationCubit>().toggleFix();
              setState(() {
                if (context.read<NavigationCubit>().state) {
                  context.read<TasksCubit>().unSelectAllTasks();
                }
              });
            },
            child: BuildTaskItem().buildTaskItem(
              ViewMode.grid,
              taskItem,
              isCheck,
              isEditMode,
              (_) => _handleCheckboxChanged(taskItem.id!),
            ),
            onTap: () {
              if (!isEditMode) {
                Navigator.push(
                  context,
                  createRoute(TaskItemScreen(tasks: taskItem)),
                ).then(
                  (_) => _loadTasks(),
                ); // Tải lại danh sách sau khi quay lại
              }
            },
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = context.read<NavigationCubit>().state;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: _buildAppBar(isEditMode),
      body: BlocBuilder<TasksCubit, TasksState>(
        builder: (context, tasksState) => _buildContent(tasksState, isEditMode),
      ),
      floatingActionButton:
          isEditMode
              ? null
              : FloatingActionButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    createRoute(TaskItemScreen(isNewTask: true)),
                  ).then(
                    (_) => _loadTasks(),
                  ); // Tải lại danh sách sau khi quay lại
                },
                child: const Icon(Icons.add),
                tooltip: 'Thêm công việc mới',
              ),
    );
  }
}
