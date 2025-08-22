import '../../index.dart';

class BuildEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onCreatePressed;

  const BuildEmptyState({super.key, this.onCreatePressed, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    // Lấy kích thước màn hình để tạo responsive UI
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.height < 600;

    return Center(
      child: SingleChildScrollView(
        // Thêm SingleChildScrollView để tránh overflow
        child: Container(
          padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
          constraints: BoxConstraints(
            maxWidth: 400, // Giới hạn chiều rộng tối đa
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min, // Đảm bảo column chỉ chiếm không gian cần thiết
            children: [
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
                decoration: const BoxDecoration(shape: BoxShape.circle),
                child: Icon(icon, size: isSmallScreen ? 48 : 64),
              ),
              SizedBox(height: isSmallScreen ? 16 : 24),
              Text(
                'Chưa có $title nào được thêm',
                textAlign: TextAlign.center, // Đảm bảo văn bản căn giữa
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                'Tạo $title đầu tiên của bạn để bắt đầu',
                textAlign: TextAlign.center, // Đảm bảo văn bản căn giữa
                style: const TextStyle(color: Colors.grey),
              ),
              SizedBox(height: isSmallScreen ? 24 : 32),
              Container(
                width: double.infinity, // Đảm bảo container chiếm toàn bộ chiều rộng
                constraints: const BoxConstraints(
                  maxWidth: 280, // Giới hạn chiều rộng tối đa của nút
                ),
                decoration: BoxDecoration(
                  gradient: AppGradients.button,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2575FC).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: onCreatePressed,
                  icon: const Icon(Icons.add_circle_outline, color: Colors.white),
                  label: Text(
                    'Tạo $title mới',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
