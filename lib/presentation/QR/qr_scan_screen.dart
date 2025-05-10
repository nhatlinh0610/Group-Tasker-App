import '/index.dart';

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});
  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  MobileScannerController scannerController = MobileScannerController();
  late AnimationController _animationController;
  late Animation<double> _animation;
  final staffRepository = StaffRepository();
  bool _hasScanned = false;
  bool _linkCopied = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0, end: 300).animate(_animationController)
      ..addListener(() {
        setState(() {});
      });
  }

  void _handleScanResult(BuildContext context, String qrCode) {
    // Tránh quét trùng lặp
    if (_hasScanned) return;
    _hasScanned = true;

    String decoded = qrCode;
    bool isBase64 = false;
    try {
      String tempDecoded = utf8.decode(base64Decode(qrCode));
      if (tempDecoded.contains('projectId:') &&
          tempDecoded.contains('projectOwnerId:')) {
        decoded = tempDecoded;
        isBase64 = true;
        print('Đã giải mã thành công mã nhóm: $decoded');
      } else {
        print('Giải mã base64 thành công nhưng không phải mã nhóm');
      }
    } catch (e) {
      // Không phải base64, coi như mã QR thông thường
      print('Không phải mã base64, xử lý như mã QR thông thường');
    }

    // Nếu là mã nhóm đã được giải mã từ base64, xử lý theo cách đặc biệt
    if (isBase64 && decoded.contains('projectId:')) {
      try {
        final parts = decoded.split(',');
        final projectId = parts[0].split(':')[1];
        final projectOwnerId = parts[1].split(':')[1];
        // Tạo yêu cầu tham gia
        staffRepository.sendJoinRequest(
          projectOwnerId: projectOwnerId,
          projectId: projectId,
          role: 'teamMember',
          expiresAt: DateTime.now().add(Duration(minutes: 5)),
        );
        print('Đã gửi yêu cầu tham gia dự án: $projectId');
        Navigator.pop(context); // Trở về màn hình trước đó
      } catch (e) {
        print('Lỗi khi xử lý mã nhóm: $e');
      }
    } else {
      // Xử lý như mã QR thông thường - giữ nguyên giá trị đã quét
      _showCopyResultDialog(context, decoded);
      print('Xử lý như mã QR thông thường: $decoded');
      // Có thể thêm xử lý mã QR thông thường ở đây nếu cần
    }

    // Reset để có thể quét tiếp sau 4s
    Future.delayed(const Duration(seconds: 4), () {
      _hasScanned = false;
    });
  }

  // Phương thức mới để hiển thị dialog với copyToClipboardContainer
  void _showCopyResultDialog(BuildContext context, String qrCode) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Kết quả quét mã QR'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Mã QR đã quét được:'),
                SizedBox(height: 10),
                _copyToClipboardContainer(qrCode),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Đóng'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  if (qrCode.startsWith('project:')) {
                    Navigator.pop(context); // Trở về màn hình trước đó
                  }
                },
                child: Text('Tiếp tục'),
              ),
            ],
          ),
    );
  }

  Widget _copyToClipboardContainer(String text) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(
              text, // Hiển thị nội dung mã QR
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: Icon(
              _linkCopied ? Icons.check : Icons.content_copy,
              color: _linkCopied ? Colors.green : Colors.blue.shade700,
            ),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: text));
              setState(() {
                _linkCopied = true;
              });
              // Reset trạng thái sau vài giây
              Future.delayed(Duration(seconds: 2), () {
                if (mounted) {
                  setState(() {
                    _linkCopied = false;
                  });
                }
              });
            },
            tooltip: 'Sao chép mã',
            iconSize: 16,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scanArea = size.width * 0.7;

    return Scaffold(
      body: Stack(
        children: [
          // Scanner
          MobileScanner(
            controller: scannerController,
            onDetect: (BarcodeCapture capture) {
              final String? qrCode = capture.barcodes.first.rawValue;
              if (qrCode != null) {
                _handleScanResult(context, qrCode);
              }
            },
          ),

          // Overlay tối
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.5)),
          ),

          // Hiệu ứng ánh sáng
          Positioned.fill(
            child: CustomPaint(painter: ScannerOverlayPainter(scanArea)),
          ),

          // Panel thông tin
          Positioned(
            top: 60,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              margin: EdgeInsets.symmetric(horizontal: 40),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Quét mã QR',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Căn chỉnh mã QR vào khung để quét',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),

          // Nút điều khiển
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildControlButton(
                  icon: Icons.flash_on,
                  label: 'Đèn Flash',
                  onPressed: () {
                    scannerController.toggleTorch();
                  },
                ),
                _buildControlButton(
                  icon: Icons.flip_camera_ios,
                  label: 'Đổi Camera',
                  onPressed: () {
                    scannerController.switchCamera();
                  },
                ),
              ],
            ),
          ),

          // Nút đóng
          Positioned(
            top: 40,
            left: 20,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: Colors.blue.shade800,
                  size: 24,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 1),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.blue.shade700, size: 22),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom Painter để tạo hiệu ứng ánh sáng
class ScannerOverlayPainter extends CustomPainter {
  final double scanArea;

  ScannerOverlayPainter(this.scanArea);

  @override
  void paint(Canvas canvas, Size size) {
    final screenWidth = size.width;
    final screenHeight = size.height;
    final centerX = screenWidth / 2;
    final centerY = screenHeight / 2;
    final left = centerX - scanArea / 2;
    final top = centerY - scanArea / 2;
    final right = centerX + scanArea / 2;
    final bottom = centerY + scanArea / 2;

    final backgroundPath =
        Path()..addRect(Rect.fromLTWH(0, 0, screenWidth, screenHeight));

    final cutoutPath =
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(left, top, right, bottom),
            Radius.circular(15),
          ),
        );

    final finalPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      cutoutPath,
    );

    canvas.drawPath(finalPath, Paint()..color = Colors.black.withOpacity(0.5));

    // Vẽ hiệu ứng ánh sáng
    final gradient = RadialGradient(
      center: Alignment.center,
      radius: 1.0,
      colors: [
        Colors.blue.withOpacity(0.1),
        Colors.blue.withOpacity(0.05),
        Colors.transparent,
      ],
      stops: [0.0, 0.5, 1.0],
    );

    canvas.drawCircle(
      Offset(centerX, centerY),
      scanArea * 0.8,
      Paint()
        ..shader = gradient.createShader(
          Rect.fromCircle(
            center: Offset(centerX, centerY),
            radius: scanArea * 0.8,
          ),
        ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
