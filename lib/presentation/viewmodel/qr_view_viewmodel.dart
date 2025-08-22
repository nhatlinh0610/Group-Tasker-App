import '/index.dart';

class QrViewViewModel {
  bool linkCopied = false;

  String generateGroupCode(GroupManager group) {
    final groupId = group.id;
    // Encode cả groupId và groupOwnerId
    final groupCode = 'groupId:$groupId';

    return base64Encode(utf8.encode(groupCode));
  }

  Future<void> copyToClipboard({
    required String text,
    required Function() onCopied,
    required Function(String) showSnackBar,
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    linkCopied = true;
    onCopied();
    showSnackBar('✅ Đã sao chép vào bộ nhớ tạm');
  }
}
