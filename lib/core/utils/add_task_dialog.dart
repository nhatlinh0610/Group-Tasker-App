import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Một dialog có thể tái sử dụng với nhiều tab và hiệu ứng đẹp
class ReusableDialog extends StatefulWidget {
  /// Tiêu đề của dialog
  final String titleOfDialog;

  /// Icon của dialog
  final IconData iconOfDialog;

  /// Danh sách các widget cho từng tab
  final List<Widget> tabContents;

  /// Tiêu đề cho từng tab
  final List<String> tabTitles;

  /// Icon cho từng tab

  /// Callback khi người dùng hoàn thành form
  final Function(Map<String, dynamic>) onSubmit;

  /// Nội dung nút submit
  final String submitButtonText;

  /// Màu gradient chính
  final Gradient backgroundGradient;

  /// Kích thước tối đa của dialog
  final Size? maxSize;

  /// Các trường dữ liệu ban đầu (nếu có)
  final Map<String, dynamic>? initialData;
  final Function(int, BuildContext)? onTabChange;
  const ReusableDialog({
    Key? key,
    required this.tabContents,
    required this.tabTitles,
    required this.titleOfDialog,
    required this.iconOfDialog,
    required this.onSubmit,
    this.submitButtonText = 'Hoàn thành',
    this.backgroundGradient = const LinearGradient(
      colors: [Color(0xFF6A3DE8), Color(0xFF5034E9)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    this.maxSize,
    this.initialData,
    this.onTabChange,
  }) : assert(
         tabContents.length == tabTitles.length,
         'Số lượng tab contents, titles  phải giống nhau',
       ),
       super(key: key);

  @override
  State<ReusableDialog> createState() => ReusableDialogState();
}

class ReusableDialogState extends State<ReusableDialog>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  int _selectedTabIndex = 0;
  Map<String, dynamic> _formData = {};

  @override
  void initState() {
    super.initState();

    // Khởi tạo dữ liệu nếu có
    if (widget.initialData != null) {
      _formData = Map.from(widget.initialData!);
    }

    // Khởi tạo AnimationController để quản lý hiệu ứng animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // Tạo hiệu ứng Fade (mờ dần) từ 0 (hoàn toàn mờ) đến 1 (hoàn toàn rõ)
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Tạo hiệu ứng Slide (trượt) từ vị trí ban đầu (dịch xuống 10%) đến vị trí cuối (không dịch chuyển)
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    // Bắt đầu chạy animation ngay khi widget được khởi tạo
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildTabContent() {
    if (_selectedTabIndex >= 0 &&
        _selectedTabIndex < widget.tabContents.length) {
      return widget.tabContents[_selectedTabIndex];
    } else {
      return const Center(child: Text('Tab không tồn tại'));
    }
  }

  void _nextTab() {
    if (_selectedTabIndex < widget.tabTitles.length - 1) {
      setState(() {
        _selectedTabIndex++;
      });
    } else {
      // Đã ở tab cuối, xử lý submit form
      _submitForm();
    }
  }

  void _previousTab() {
    if (_selectedTabIndex > 0) {
      setState(() {
        _selectedTabIndex--;
      });
    }
  }

  void onTabChange(int index) {
    final state = context.findAncestorStateOfType<ReusableDialogState>();
    if (state != null) {
      state.onTabChange(index);
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Animation khi submit thành công
      _animationController.reverse().then((_) {
        // Gọi callback với dữ liệu từ form
        widget.onSubmit(_formData);

        // Đóng dialog
        Navigator.of(context).pop();
      });
    }
  }

  // Effect tạo cảm giác neumorphism
  List<BoxShadow> get _neuShadow {
    return [
      BoxShadow(
        color: Colors.white.withOpacity(0.9),
        offset: const Offset(-4, -4),
        blurRadius: 10,
        spreadRadius: 1,
      ),
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        offset: const Offset(4, 4),
        blurRadius: 10,
        spreadRadius: 1,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Colors.purple; // Màu chính cho các elements
    final Color lightColor = Colors.purple.shade50; // Màu nhạt của primary
    final Color darkColor = Colors.purple.shade800; // Màu đậm hơn của primary

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 8.0 * _fadeAnimation.value,
            sigmaY: 8.0 * _fadeAnimation.value,
          ),
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: widget.maxSize?.width ?? 550,
                    maxHeight: widget.maxSize?.height ?? 700,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 0,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header with Glassmorphism effect
                      Container(
                        height: 120,
                        decoration: BoxDecoration(
                          gradient: widget.backgroundGradient,
                        ),
                        child: Stack(
                          children: [
                            // Background pattern
                            Positioned.fill(
                              child: Opacity(
                                opacity: 0.1,
                                child: CustomPaint(
                                  painter: BubblePatternPainter(),
                                ),
                              ),
                            ),
                            // Content
                            Padding(
                              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              widget.iconOfDialog,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              widget.titleOfDialog,
                                              style: GoogleFonts.montserrat(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed:
                                            () => Navigator.of(context).pop(),
                                        icon: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              0.2,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Text(
                                    widget.tabTitles[_selectedTabIndex],
                                    style: GoogleFonts.montserrat(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Progress bar
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        child: Row(
                          children: List.generate(
                            widget.tabTitles.length,
                            (index) => Expanded(
                              child: Container(
                                height: 4,
                                margin: EdgeInsets.only(
                                  right:
                                      index < widget.tabTitles.length - 1
                                          ? 4
                                          : 0,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      index <= _selectedTabIndex
                                          ? primaryColor
                                          : Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Tab indicator với thiết kế cân đối và tinh tế hơn
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                      // Form content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                          child: Form(
                            key: _formKey,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (
                                Widget child,
                                Animation<double> animation,
                              ) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0.1, 0),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                );
                              },
                              layoutBuilder: (currentChild, previousChildren) {
                                return currentChild ?? const SizedBox();
                              },
                              child: _buildTabContent(),
                            ),
                          ),
                        ),
                      ),

                      // Footer buttons
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Row(
                          children: [
                            if (_selectedTabIndex > 0)
                              Expanded(
                                child: InkWell(
                                  onTap: _previousTab,
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: lightColor,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: _neuShadow,
                                    ),
                                    child: Center(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.arrow_back_rounded,
                                            size: 18,
                                            color: primaryColor,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Quay lại',
                                            style: GoogleFonts.montserrat(
                                              color: primaryColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            if (_selectedTabIndex > 0)
                              const SizedBox(width: 16),
                            Expanded(
                              flex: _selectedTabIndex > 0 ? 2 : 1,
                              child: InkWell(
                                onTap:
                                    _selectedTabIndex <
                                            widget.tabTitles.length - 1
                                        ? _nextTab
                                        : _submitForm,
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: widget.backgroundGradient,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: primaryColor.withOpacity(0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          _selectedTabIndex <
                                                  widget.tabTitles.length - 1
                                              ? 'Tiếp tục'
                                              : widget.submitButtonText,
                                          style: GoogleFonts.montserrat(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          _selectedTabIndex <
                                                  widget.tabTitles.length - 1
                                              ? Icons.arrow_forward_rounded
                                              : Icons.check_circle_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Vẽ các pattern hình tròn cho background header
class BubblePatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;

    final random = Random(42); // Sử dụng seed cố định để tạo pattern đồng nhất

    for (int i = 0; i < 20; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = 4.0 + random.nextDouble() * 20;

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Ví dụ sử dụng dialog
//   // Hiển thị dialog
//   showDialog(
//     context: context,
//     builder: (context) {
//       return ReusableDialog(
//         titleOfDialog: "Thêm công việc mới",
//         iconOfDialog: Icons.task_alt,
//         tabTitles: ["Thông tin cơ bản", "Thời hạn", "Trạng thái"],
//         tabIcons: [Icons.info_outline, Icons.calendar_month, Icons.list_alt],
//         tabContents: [basicInfoTab({}), deadlineTab({}), statusTab({})],
//         submitButtonText: "Lưu công việc",
//         onSubmit: (formData) {
//           // Xử lý dữ liệu từ form
//           print("Form data: $formData");
//           // Ví dụ: tạo task mới từ formData
//           // final newTask = Task(
//           //   id: 'task_${Random().nextInt(10000)}',
//           //   name: formData['name'],
//           //   description: formData['description'],
//           //   deadline: formData['deadline'],
//           //   phaseId: phaseId,
//           //   status: formData['status'],
//           //   assignedStaffIds: formData['assignedStaffIds'] ?? [],
//           //   progress: 0,
//           // );
//         },
//       );
//     },
//   );
// }
