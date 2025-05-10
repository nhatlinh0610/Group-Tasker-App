import 'dart:io';

import 'package:flutter/material.dart';
import 'package:todo/presentation/taskitem/widget/task_info_header_widget.dart';

import '../../../data/models/task_item.dart';
import '../../../data/models/tasks.dart';

class BuildBodyTasksItem {
  Widget buildBodyTasksItem({
    required TextEditingController titleController,
    required TextEditingController topContentController,
    required TextEditingController bottomContentController,
    required Tasks tasks,
    required BuildContext context,
    required Function updateTaskItemContent,
    required Function addTaskItemTypeText,
    required bool isModified,
    required Function onSave,
    required List<TextEditingController> contentControllers,
    FocusNode? bottomContentFocusNode,
    ScrollController? scrollController,
  }) {
    return Container(
      decoration:
          tasks.image_url != null && tasks.image_url!.isNotEmpty
              ? BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(tasks.image_url!),
                  fit: BoxFit.cover,
                  opacity: 0.1,
                  onError: (exception, stackTrace) {
                    print("Lỗi khi tải hình nền từ: ${tasks.image_url}");
                    print("Chi tiết lỗi: $exception");
                  },
                ),
              )
              : const BoxDecoration(),

      // Sử dụng BoxDecoration trống nếu không có ảnh nền
      child: CustomScrollView(
        controller: scrollController,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.only(left: 8.0, right: 8.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                TaskInfoHeaderWidget(tasks),
                TextField(
                  controller: titleController,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Tiêu đề',
                  ),
                ),
                Divider(),
                _buildContentField(
                  topContentController,
                  context,
                  addTaskItemTypeText,
                  bottomContentFocusNode,
                  first: true,
                ),
                // Danh sách các mục công việc
                ..._buildTaskItemsList(
                  tasks,
                  context,
                  topContentController,
                  addTaskItemTypeText,
                  updateTaskItemContent,
                  contentControllers,
                ),
                _buildContentField(
                  bottomContentController,
                  context,
                  addTaskItemTypeText,
                  bottomContentFocusNode,
                  first: false,
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentField(
    TextEditingController controller,
    BuildContext context,
    Function addTaskItemTypeText,
    FocusNode? focusNode, {
    required bool first,
  }) {
    return TextField(
      controller: controller,
      // focusNode: focusNode,
      style: const TextStyle(fontSize: 16),
      decoration: const InputDecoration(border: InputBorder.none),
      maxLines: null,
      textInputAction: TextInputAction.newline,
      // Đặt keyboardType là multiline để bật tính năng xuống dòng
      onTapOutside: (text) {
        final text = controller.text;
        if (text.isNotEmpty) {
          addTaskItemTypeText(text, first);
          controller.clear(); // Xóa TextField sau khi submit
        }
      },
    );
  }

  List<Widget> _buildTaskItemsList(
    Tasks tasks,
    BuildContext context,
    TextEditingController contentController,
    Function addTaskItemTypeText,
    Function updateTaskItemContent,
    List<TextEditingController> contentControllers,
  ) {
    return tasks.taskItem.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      if (item.type == TaskItemType.text) {
        return _buildTextItem(
          item,
          index,
          updateTaskItemContent,
          contentControllers,
        );
      } else if (item.type == TaskItemType.img) {
        return _buildImageItem(
          item,
          context,
          contentController,
          addTaskItemTypeText,
        );
      }

      return const SizedBox(); // Cho các loại không xác định
    }).toList();
  }

  Widget _buildTextItem(
    TaskItem item,
    int index,
    Function updateTaskItemContent,
    List<TextEditingController> contentControllers,
  ) {
    return TextField(
      controller: contentControllers[index],
      style: const TextStyle(fontSize: 16),
      decoration: const InputDecoration(border: InputBorder.none),
      maxLines: null,
      onChanged: (text) {
        if (text.isNotEmpty) {
          updateTaskItemContent(index, text);
        }
      },
    );
  }

  /// Tạo widget hiển thị cho mục công việc loại hình ảnh
  Widget _buildImageItem(
    TaskItem item,
    BuildContext context,
    TextEditingController contentController,
    Function addTaskItemTypeText,
  ) {
    final imagePath = item.content ?? '';
    final imageFile = File(imagePath);
    final screenWidth = MediaQuery.of(context).size.width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_buildImageContent(imageFile, screenWidth)],
    );
  }

  /// Tạo widget hiển thị nội dung hình ảnh với xử lý lỗi
  Widget _buildImageContent(File imageFile, double screenWidth) {
    try {
      if (imageFile.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8.0),
          child: Image.file(
            imageFile,
            width: screenWidth,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return _buildImageErrorWidget('Lỗi hiển thị ảnh');
            },
          ),
        );
      } else {
        return _buildImageErrorWidget('Không tìm thấy ảnh');
      }
    } catch (e) {
      return _buildImageErrorWidget('Lỗi: $e');
    }
  }

  /// Tạo widget hiển thị lỗi khi không thể hiển thị hình ảnh
  Widget _buildImageErrorWidget(String errorMessage) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 48, color: Colors.grey),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
