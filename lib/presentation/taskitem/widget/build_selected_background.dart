import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo/bloc/tasks/tasks_cubit.dart';
import 'package:todo/bloc/tasks/tasks_state.dart';
import 'package:todo/data/models/tasks.dart';

class BuildSelectedBackground extends StatelessWidget {
  final Tasks tasks;
  final Function(String) onImageSelected;

  const BuildSelectedBackground({
    super.key,
    required this.tasks,
    required this.onImageSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TasksCubit, TasksState>(
      builder: (BuildContext context, TasksState state) {
        return Dialog(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            itemCount: state.image_urls.length,
            itemBuilder: (context, index) {
              final imageUrl = state.image_urls[index];
              // Kiểm tra xem ảnh hiện tại có phải là ảnh được chọn không
              final bool isSelected = tasks.image_url == imageUrl;

              return GestureDetector(
                onTap: () async {
                  onImageSelected(imageUrl); // Gọi callback với ảnh được chọn
                  Navigator.pop(context); // Đóng dialog
                },
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        imageUrl,
                        // Sửa lỗi: dùng imageUrl thay vì chuỗi cố định 'image_url'
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                    if (isSelected)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue, width: 3),
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
