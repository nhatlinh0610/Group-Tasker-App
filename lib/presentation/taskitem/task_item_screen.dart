import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:todo/bloc/tasks/tasks_state.dart';
import 'package:todo/core/utils/pick_image_utils.dart';
import 'package:todo/data/models/task_item.dart';
import 'package:todo/data/models/tasks.dart';
import 'package:todo/presentation/taskitem/widget/build_app_bar.dart';
import 'package:todo/presentation/taskitem/widget/build_body_tasksitem.dart';

import '../../bloc/tasks/tasks_cubit.dart';

class TaskItemScreen extends StatefulWidget {
  final Tasks? tasks;
  final bool isNewTask;

  const TaskItemScreen({super.key, this.tasks, this.isNewTask = false});

  @override
  State<TaskItemScreen> createState() => _TaskItemScreenState();
}

class _TaskItemScreenState extends State<TaskItemScreen> {
  final FocusNode _titleFocusNode = FocusNode();
  final FocusNode _bottomContentFocusNode = FocusNode();
  late TextEditingController _titleController;
  late TextEditingController _topContentController;
  late TextEditingController _bottomContentController;
  late List<TextEditingController> _contentControllers;
  final ScrollController _scrollController = ScrollController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  // Trạng thái
  bool _isModified = false;
  bool _isSaving = false;
  late Tasks _currentTask;
  late List<TaskItem> _taskItems;

  @override
  void initState() {
    super.initState();
    _initializeTask();
    _setupControllers();
    // Tự động focus vào trường tiêu đề khi mở màn hình
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_titleFocusNode);
    });
  }

  void _updateBackgroundImage(String newImageUrl) {
    setState(() {
      _currentTask = _currentTask.copyWith(image_url: newImageUrl);
      _isModified = true;
    });
  }

  void _initializeTask() {
    if (widget.isNewTask) {
      _currentTask = Tasks(
        title: '',
        status: 'chưa hoàn thành',
        created_at: DateTime.now(),
        image_url: '',
        is_pinned: 0,
        taskItem: [],
      );
      _taskItems = [];
      _contentControllers = [];
    } else {
      if (widget.tasks == null) {
        throw Exception('Tasks không thể là null khi isNewTask là false');
      }
      _currentTask = widget.tasks!;
      _taskItems = List.from(widget.tasks!.taskItem);
      _contentControllers =
          _taskItems
              .map((item) => TextEditingController(text: item.content))
              .toList();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _topContentController.dispose();
    _bottomContentController.dispose();

    _titleFocusNode.dispose();
    _bottomContentFocusNode.dispose();
    _contentControllers.forEach((controller) => controller.dispose());
    super.dispose();
  }

  void _setupControllers() {
    _titleController = TextEditingController(text: _currentTask.title);
    _topContentController = TextEditingController();
    _bottomContentController = TextEditingController();
    _titleController.addListener(_onTitleChanged);
  }

  /// Được gọi khi người dùng thay đổi tiêu đề
  void _onTitleChanged() {
    if (_titleController.text != _currentTask.title) {
      setState(() {
        _currentTask = _currentTask.copyWith(title: _titleController.text);
        _isModified = true;
      });
    }
  }

  /// Cập nhật nội dung của task item tại vị trí index
  void _updateTaskItemContent(int index, String newContent) {
    if (index >= 0 &&
        index < _taskItems.length &&
        _taskItems[index].content != newContent) {
      setState(() {
        _taskItems[index] = _taskItems[index].copyWith(content: newContent);
        _currentTask = _currentTask.copyWith(taskItem: _taskItems);
        _isModified = true;
      });
    }
  }

  /// Thêm một task item mới loại text
  void _addTaskItemTypeText(String? content, bool? first) {
    final newTaskItem = TaskItem(
      taskId: _currentTask.id, // Sử dụng ID của task hiện tại nếu có
      content: content ?? '',

      type: TaskItemType.text,
      createdAt: DateTime.now(),
    );
    final newController = TextEditingController(text: content ?? '');
    setState(() {
      if (first == true) {
        _taskItems.insert(0, newTaskItem); // Thêm vào vị trí đầu tiên (index 0)
        _contentControllers.insert(0, newController);
        _isModified = true;
      } else {
        _contentControllers.add(newController);
        _taskItems.add(newTaskItem);
        // Focus vào trường cuối sau khi UI cập nhật
        Future.microtask(() => _bottomContentFocusNode.requestFocus());

        // Cuộn xuống cuối để hiển thị trường nhập liệu cuối
        Future.microtask(() {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent + 100, // Thêm padding
              duration: Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
      _currentTask = _currentTask.copyWith(taskItem: _taskItems);
      _isModified = true;
    });

    // Cập nhật task nếu không phải task mới
    if (!widget.isNewTask) {
      _updateTaskInBloc();
    }
  }

  /// Cập nhật task hiện tại trong TasksCubit
  Future<void> _updateTaskInBloc() async {
    try {
      await context.read<TasksCubit>().updateTask(_currentTask);
    } catch (e) {
      _showErrorSnackBar('Lỗi khi cập nhật: $e');
    }
  }

  /// Thêm một task item mới loại hình ảnh từ nguồn được chọn
  Future<void> _addImageTaskItem(ImageSource source) async {
    try {
      final File? image = await PickImageUtils().pickImage(source, context);

      if (image != null) {
        final newTaskItem = TaskItem(
          type: TaskItemType.img,
          createdAt: DateTime.now(),
          content: image.path,
        );

        setState(() {
          _taskItems.add(newTaskItem);
          _currentTask = _currentTask.copyWith(taskItem: _taskItems);
          _isModified = true;
        });

        Navigator.pop(context); // Đóng bottom sheet
      }
    } catch (e) {
      _showErrorSnackBar('Không thể chọn ảnh: $e');
    }
  }

  /// Hiển thị bottom sheet để chọn nguồn ảnh
  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Chụp ảnh'),
                onTap: () => _addImageTaskItem(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.image_outlined),
                title: const Text('Chọn từ thư viện'),
                onTap: () => _addImageTaskItem(ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Lưu task hiện tại
  Future<void> _saveTask() async {
    // Kiểm tra nếu task mới hoàn toàn trống, không cần lưu
    if (widget.isNewTask && _currentTask.title.isEmpty && _taskItems.isEmpty) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      if (widget.isNewTask) {
        await context.read<TasksCubit>().addTasks(_currentTask);
        _showSuccessSnackBar('Đã thêm công việc');
      } else {
        await context.read<TasksCubit>().updateTask(_currentTask);
        _showSuccessSnackBar('Đã cập nhật công việc');
      }

      setState(() {
        _isModified = false;
      });

      Navigator.pop(context);
    } catch (e) {
      _showErrorSnackBar('Lỗi khi lưu: $e');
      setState(() {
        _isSaving = false;
      });
    }
  }

  /// Hiển thị thông báo lỗi
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  /// Hiển thị thông báo thành công
  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TasksCubit, TasksState>(
      buildWhen: (previous, current) => previous.tasks != current.tasks,
      builder: (context, state) {
        Tasks displayedTask;
        if (widget.isNewTask) {
          displayedTask = _currentTask; // Task mới dùng _currentTask
        } else {
          displayedTask = state.tasks.firstWhere(
            (t) => t.id == widget.tasks!.id,
            orElse: () => _currentTask, // Nếu không tìm thấy, dùng _currentTask
          );
        }
        return Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: BuildAppBar(
            tasks: displayedTask,
            isEdit: _isModified,
            onSave: _saveTask,
            updateBackgroundImage: _updateBackgroundImage,
          ),

          body: BuildBodyTasksItem().buildBodyTasksItem(
            titleController: _titleController,
            topContentController: _topContentController,
            bottomContentController: _bottomContentController,
            tasks: _currentTask,
            context: context,
            updateTaskItemContent: _updateTaskItemContent,
            addTaskItemTypeText: _addTaskItemTypeText,
            isModified: _isModified,
            onSave: _saveTask,
            contentControllers: _contentControllers,
            bottomContentFocusNode: _bottomContentFocusNode,
            scrollController: _scrollController,
          ),
          bottomNavigationBar: BottomAppBar(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.check_circle_outline),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.camera_alt_outlined),
                  onPressed: () {
                    _showImageSourceOptions();
                  },
                ),
                IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
                IconButton(
                  icon: const Icon(Icons.mic),
                  onPressed: () {
                    // Xử lý ghi âm
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
