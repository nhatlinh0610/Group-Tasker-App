import '../../index.dart';

class GroupManagementViewmodel {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final int maxLength = 15;
  get currentUser => _auth.currentUser;
  bool checkAuthentication(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        SnackBarHelper.showError(context, 'Bạn cần đăng nhập để sử dụng tính năng này');
      });
      return false;
    }
    return true;
  }

  void showProjectManagerCreationDialog({
    required BuildContext context,
    required TextEditingController textController,
  }) {
    CreateProjectDialog.show(context: context, textController: textController);
  }
}
