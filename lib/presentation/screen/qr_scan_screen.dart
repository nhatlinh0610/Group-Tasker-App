import '/index.dart';
import '../viewmodel/qr_scan_viewmodel.dart';
import '../widgets/scanner_overlay.dart';

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final viewModel = QrScanViewModel();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    viewModel.dispose();
    super.dispose();
  }

  void _showQrResult(String code) {
    final isDark = ThemeHelper.isDarkMode(context);
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: isDark ? Colors.grey[800] : Colors.white,
            title: Text(
              'Kết quả quét',
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
            content: _buildCopyWidget(code, isDark),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Đóng'))],
          ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  Widget _buildCopyWidget(String text, bool isDark) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[700] : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.grey[600]! : Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(child: Text(text, overflow: TextOverflow.ellipsis)),
          IconButton(
            icon: Icon(viewModel.linkCopied ? Icons.check : Icons.copy),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: text));
              setState(() => viewModel.linkCopied = true);
              Future.delayed(Duration(seconds: 2), () {
                if (mounted) setState(() => viewModel.linkCopied = false);
              });
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeHelper.isDarkMode(context);
    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? Colors.grey[800] : Colors.blue,
        foregroundColor: Colors.white,
        title: Text('Quét mã QR'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: Icon(Icons.qr_code_scanner), text: 'Quét'),
            Tab(icon: Icon(Icons.keyboard), text: 'Nhập'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildScannerTab(), _buildManualInputTab()],
      ),
    );
  }

  Widget _buildScannerTab() {
    final isDark = ThemeHelper.isDarkMode(context);
    final scanArea = MediaQuery.of(context).size.width * 0.7;

    return Stack(
      children: [
        MobileScanner(
          controller: viewModel.scannerController,
          onDetect: (capture) {
            final code = capture.barcodes.first.rawValue;
            if (code != null) {
              viewModel.processQrCode(
                qrCode: code,
                context: context,
                onShowQrResult: _showQrResult,
                onError: _showError,
              );
            }
          },
        ),
        Positioned.fill(child: CustomPaint(painter: ScannerOverlayPainter(scanArea, isDark))),
        _buildControlButtons(isDark),
      ],
    );
  }

  Widget _buildManualInputTab() {
    final isDark = ThemeHelper.isDarkMode(context);
    final textColor = isDark ? Colors.white : Colors.black;

    return Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            controller: viewModel.codeController,
            style: TextStyle(color: textColor),
            decoration: InputDecoration(
              labelText: 'Mã QR',
              suffixIcon: IconButton(
                icon: Icon(Icons.paste),
                onPressed: () async {
                  final data = await Clipboard.getData('text/plain');
                  if (data?.text != null) {
                    viewModel.codeController.text = data!.text!;
                  }
                },
              ),
            ),
            maxLines: 3,
          ),
          ElevatedButton(
            onPressed: () {
              final code = viewModel.codeController.text.trim();
              if (code.isNotEmpty) {
                viewModel.processQrCode(
                  qrCode: code,
                  context: context,
                  onShowQrResult: _showQrResult,
                  onError: _showError,
                );
              } else {
                _showError('Vui lòng nhập mã QR');
              }
            },
            child: Text('Xử lý mã'),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButtons(bool isDark) {
    return Positioned(
      bottom: 40,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildControlButton(
            Icons.flash_on,
            'Flash',
            viewModel.scannerController.toggleTorch,
            isDark,
          ),
          _buildControlButton(
            Icons.flip_camera_ios,
            'Đổi Camera',
            viewModel.scannerController.switchCamera,
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton(IconData icon, String label, VoidCallback onPressed, bool isDark) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800] : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(children: [Icon(icon, color: Colors.blue), SizedBox(width: 8), Text(label)]),
      ),
    );
  }
}
