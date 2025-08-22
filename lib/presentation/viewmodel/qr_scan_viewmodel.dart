import '/index.dart';

class QrScanViewModel {
  final scannerController = MobileScannerController();
  final codeController = TextEditingController();
  final staffRepository = StaffRepository();
  bool hasScanned = false;
  bool linkCopied = false;

  void dispose() {
    scannerController.dispose();
    codeController.dispose();
  }

  void processQrCode({
    required String qrCode,
    required BuildContext context,
    required void Function(String) onShowQrResult,
    required void Function(String) onError,
  }) {
    if (hasScanned) return;
    hasScanned = true;
    String decoded = qrCode;

    try {
      // Decode base64 nếu có
      String tempDecoded = utf8.decode(base64Decode(qrCode));
      if (tempDecoded.contains('groupId:')) {
        decoded = tempDecoded;
      }
    } catch (_) {
      // Không phải base64 thì giữ nguyên
    }

    if (decoded.contains('groupId:')) {
      _handleGroupCode(decoded, context, onError);
    } else {
      onShowQrResult(qrCode);
    }

    // Reset scan flag sau 4s
    Future.delayed(const Duration(seconds: 4), () {
      hasScanned = false;
    });
  }

  Future<void> _handleGroupCode(String decoded, BuildContext context, void Function(String) onError) async {
    try {
      // Tách groupId và groupOwnerId từ chuỗi
      final parts = decoded.split(',');
      final groupId = parts[0].split(':')[1].trim();

      final result = await staffRepository.sendJoinRequest(
        groupId: groupId,
        role: 'teamMember',
        expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      );

      if (result) {
        Navigator.pop(context);
      } else {
        onError('❌ Không thể gửi yêu cầu tham gia nhóm');
      }
    } catch (e) {
      onError('❌ Lỗi xử lý mã nhóm: $e');
    }
  }
}
