import '../../../../index.dart';

class CreateProjectDialog {
  static const int maxLength = 15;
  static void show({required BuildContext context, required TextEditingController textController}) {
    textController.clear();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                decoration: BoxDecoration(gradient: AppGradients.dialog, borderRadius: borderRadiusGeometry16),
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Tạo nhóm', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                    const SizedBox(height: 16),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: textController,
                      builder: (context, value, child) {
                        return TextField(
                          controller: textController,
                          maxLength: maxLength,
                          style: TextStyle(color: Colors.white),
                          onChanged: (value) {
                            setState(() {});
                          },
                          decoration: InputDecoration(
                            hintText: 'Nhập tên nhóm',
                            hintStyle: TextStyle(color: Colors.white),
                            filled: true,
                            prefixIcon: Icon(Icons.group, color: accentColor),
                            counterStyle: TextStyle(color: value.text.length == maxLength ? Colors.red : Colors.grey),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: Text('Hủy', style: TextStyle(color: Colors.grey[600])),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed:
                              textController.text.isEmpty
                                  ? null // Vô hiệu hóa nút nếu quá giới hạn hoặc trống
                                  : () {
                                    createProjectManager(context: context, name: textController.text);
                                    Navigator.of(context).pop();
                                  },
                          child: Text('Tạo'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static void createProjectManager({required String name, required BuildContext context}) async {
    if (name.length > maxLength) {
      SnackBarHelper.showError(context, backgroundColor: accentPurple, 'Tên nhóm không được quá $maxLength ký tự');
      return;
    }
    if (name.isNotEmpty) {
      context.read<GroupManagerCubit>().createProjectManager(name: name, context: context);
    } else {
      if (name.isEmpty) {
        SnackBarHelper.showError(context, 'Tên nhóm không được để trống');
      } else if (name.length > maxLength) {
        SnackBarHelper.showError(context, 'Tên nhóm không được quá $maxLength ký tự');
      }
    }
  }
}
