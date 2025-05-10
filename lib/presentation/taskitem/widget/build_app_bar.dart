import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo/presentation/taskitem/widget/reminder_dialog.dart';

import '../../../bloc/tasks/tasks_cubit.dart';
import '../../../data/models/tasks.dart';
import 'build_selected_background.dart';

// Widget chính cho AppBar
class BuildAppBar extends StatefulWidget implements PreferredSizeWidget {
  final Tasks tasks;
  final bool isEdit;
  final VoidCallback onSave;
  final Function(String) updateBackgroundImage;

  const BuildAppBar({
    super.key,
    required this.tasks,
    this.isEdit = false,
    required this.onSave,
    required this.updateBackgroundImage,
  });

  @override
  State<BuildAppBar> createState() => _BuildAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _BuildAppBarState extends State<BuildAppBar> {
  static const String pinOption = 'Ghim';
  static const String unpinOption = 'Bỏ ghim';

  // Xóa task
  Future<void> _deleteTask(BuildContext context) async {
    try {
      final taskId = widget.tasks.id;
      if (taskId == null) {
        _showSnackBar(context, 'Lỗi: Không tìm thấy ID của task');
        return;
      }
      await context.read<TasksCubit>().deleteTask(taskId);
      _showSnackBar(context, 'Đã xóa ${widget.tasks.title}');
      Navigator.pop(context);
    } catch (e) {
      _showSnackBar(context, 'Không thể xóa ghi chú. Lỗi: $e');
    }
  }

  // Hiển thị SnackBar
  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // Lấy icon cho từng tùy chọn
  IconData _getIconForChoice(String choice) {
    const iconMap = {
      'Tìm': Icons.search,
      pinOption: Icons.push_pin,
      unpinOption: Icons.push_pin_outlined,
      'Giao diện': Icons.palette,
      'Đặt lời nhắc': Icons.alarm,
      'Xóa': Icons.delete,
    };
    return iconMap[choice] ?? Icons.help;
  }

  // Xử lý ghim/bỏ ghim task
  void _togglePin(BuildContext context) {
    final newPinnedState = widget.tasks.is_pinned == 0 ? 1 : 0;
    final updatedTask = widget.tasks.copyWith(is_pinned: newPinnedState);
    context.read<TasksCubit>().updateTask(updatedTask);
    _showSnackBar(
      context,
      newPinnedState == 1 ? 'Đã ghim ghi chú' : 'Đã bỏ ghim ghi chú',
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = [
      'Tìm',
      widget.tasks.is_pinned == 0 ? pinOption : unpinOption,
      'Giao diện',
      'Đặt lời nhắc',
      'Xóa',
    ];

    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: widget.isEdit ? widget.onSave : () => Navigator.pop(context),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () {
              // Logic chia sẻ (nếu cần)
            },
            child: const Icon(Icons.share_rounded),
          ),
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          itemBuilder:
              (context) =>
                  options.map((choice) {
                    return PopupMenuItem<String>(
                      value: choice,
                      child: Row(
                        children: [
                          Icon(_getIconForChoice(choice)),
                          const SizedBox(width: 8),
                          Text(choice),
                        ],
                      ),
                    );
                  }).toList(),
          onSelected: (choice) {
            switch (choice) {
              case 'Xóa':
                showDialog(
                  context: context,
                  builder:
                      (_) => AlertDialog(
                        title: const Text('Xác nhận xóa'),
                        content: const Text(
                          'Bạn có chắc muốn xóa ghi chú này?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Hủy'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _deleteTask(context);
                            },
                            child: const Text('Xóa'),
                          ),
                        ],
                      ),
                );
                break;
              case pinOption:
              case unpinOption:
                _togglePin(context);
                break;
              case 'Giao diện':
                showDialog(
                  context: context,
                  builder:
                      (_) => BuildSelectedBackground(
                        tasks: widget.tasks,
                        onImageSelected: widget.updateBackgroundImage,
                      ),
                );
                break;
              case 'Đặt lời nhắc':
                showDialog(
                  context: context,
                  builder: (_) => ReminderDialog(taskId: widget.tasks!.id!),
                );
                break;
              case 'Tìm':
                // Logic tìm kiếm (nếu cần)
                break;
            }
          },
        ),
      ],
    );
  }
}
