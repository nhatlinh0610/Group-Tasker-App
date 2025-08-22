import '../../../../../../index.dart';

class SubmitDocumentDialog {
  static const int maxFileSizeInMB = 10;
  static const int maxFileSizeInBytes = maxFileSizeInMB * 1024 * 1024;

  static const List<String> allowedImageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'];

  static const List<String> allowedDocExtensions = ['.pdf', '.doc', '.docx', '.txt', '.rtf'];
  static void show(BuildContext context, Assignment assignment, CloudinaryService cloudinary) async {
    File? selectedFile;
    String? selectedFileName;
    bool isImage = false;
    final publicId = assignment.publicId;
    final staffId = assignment.memberId;
    final taskId = assignment.taskId;
    final currentState = context.read<GroupManagerCubit>().state;

    if (assignment.publicId != '' && assignment.documentUrls != '') {
      if (currentState is GroupManagerDetailLoaded) {
        bool result = await DialogHelper.showDeleteConfirmation(context: context, itemDescription: 'Document đã nộp');
        if (result && context.mounted) {
          print('Deleting document with publicId: $publicId');
          context.read<GroupManagerCubit>().deleteDocument(
            projectManager: currentState.groupManager,
            cloudinary: cloudinary,
            publicId: publicId,
          );
        }
      }
    } else {
      showDialog(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setState) {
              return DefaultTabController(
                length: 1,
                child: AlertDialog(
                  title: const Text('Nộp tài liệu'),
                  content: SizedBox(
                    height: 300,
                    width: double.maxFinite,
                    child: Column(
                      children: [
                        const TabBar(tabs: [Tab(text: 'Chọn file hoặc ảnh')]),
                        Expanded(
                          child: TabBarView(
                            children: [
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    ElevatedButton(
                                      onPressed: () async {
                                        final result = await FilePicker.platform.pickFiles();
                                        if (result != null && result.files.first.path != null) {
                                          setState(() {
                                            selectedFile = File(result.files.first.path!);
                                            selectedFileName = result.files.first.name;
                                            isImage = _isImageFile(selectedFileName!);
                                          });
                                        }
                                      },
                                      child: const Text('Chọn file hoặc ảnh từ thiết bị'),
                                    ),
                                    const SizedBox(height: 10),
                                    if (selectedFile != null)
                                      isImage
                                          ? Image.file(selectedFile!, height: 150)
                                          : Text('Đã chọn: $selectedFileName'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Hủy')),
                    if (selectedFile != null)
                      ElevatedButton(
                        onPressed: () async {
                          if (currentState is GroupManagerDetailLoaded) {
                            context.read<GroupManagerCubit>().uploadDocument(
                              selectedFile: selectedFile!,
                              staffId: staffId,
                              taskId: taskId,
                              projectManager: currentState.groupManager,
                              cloudinary: cloudinary,
                            );
                          }
                          if (context.mounted) Navigator.pop(dialogContext);
                        },
                        child: const Text('Nộp'),
                      ),
                  ],
                ),
              );
            },
          );
        },
      );
    }
  }

  static bool _isImageFile(String fileName) {
    final imageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'];
    return imageExtensions.any((ext) => fileName.toLowerCase().endsWith(ext));
  }
}
