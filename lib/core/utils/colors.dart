import '../../../index.dart';

const Color ultraLightPurple = Color(0xFFF5F3FF);
const Color darkPurple = Color(0xFF6D28D9);
const Color primary = Color(0xFF9370DB); // Màu tím chính
const Color primaryLight = Color(0xFFE6E6FA); // Màu tím nhạt
const Color primaryDark = Color(0xFF7A5DC7); // Màu tím đậm
const Color primaryPurple = Color(0xFF9F99C7); // Đậm hơn từ màu trung gian
const Color lightPurple = Color(0xFFB7A3CD); // Đậm hơn từ tím nhạt
// Màu phụ
const Color secondary = Color(0xFF8A2BE2); // Màu tím hoa cà
const Color accent = Color(0xFFBA55D3); // Màu tím nhạt accent

// Màu nền
const Color background = Color(0xFFF5F5F5); // Màu nền chính
const Color surfaceLight = Color(0xFFFEFEFE); // Màu bề mặt sáng
const Color surfaceDark = Color(0xFFF0F0F0); // Màu bề mặt tối hơn

// Màu trạng thái
const Color success = Color(0xFF4CAF50); // Màu thành công (xanh lá)
const Color error = Color(0xFFE53935); // Màu lỗi (đỏ)
const Color warning = Color(0xFFFF9800); // Màu cảnh báo (cam)
const Color info = Color(0xFF2196F3); // Màu thông tin (xanh dương)

// Màu chữ
const Color textPrimary = Color(0xFF212121); // Màu chữ chính
const Color textSecondary = Color(0xFF757575); // Màu chữ phụ
const Color textLight = Color(0xFFBDBDBD); // Màu chữ nhạt
const Color textOnPrimary = Color(0xFFFFFFFF); // Màu chữ trên nền chính

// Màu viền
const Color border = Color(0xFFE0E0E0); // Màu viền chính
const Color divider = Color(0xFFEEEEEE); // Màu đường phân cách

// Độ trong suốt
double opacityHigh = 0.9;
double opacityMedium = 0.6;
double opacityLow = 0.3;
double opacityVeryLow = 0.1;

const Color veryLightPurple = Color(0xFFC7BCDB); // Đậm hơn từ phiên bản nhạt
const Color accentPurple = Color(0xFF7AAFC8); // Đậm hơn từ xanh biển nhạt
// Gradient chủ đạo
const List<Color> primaryGradient = [primary, primaryLight];

// Gradient cho card
const Color primaryColor = Color(0xFF6C63FF);
const Color accentColor = Color(0xFFFF6584);
const Color backgroundStart = Color(0xFF2A2D3E);
const Color backgroundEnd = Color(0xFF212332);
const Color cardColor = Color(0xFF2A2D3E);
const Color iconPopupMenuItemColor = Color(0xFF9D8CC7);

// Bổ sung các màu mới
// Màu bổ sung cho đa dạng
const Color deepPurple = Color(0xFF673AB7);
const Color ultraDeepPurple = Color(0xFF4A148C);
const Color lavender = Color(0xFFE1BEE7);
const Color palePurple = Color(0xFFD1C4E9);

// Màu bổ sung cho dark mode
const Color darkBackground = Color(0xFF121212);
const Color darkSurface = Color(0xFF1E1E1E);
const Color darkCard = Color(0xFF252525);
const Color darkTextPrimary = Color(0xFFE1E1E1);
const Color darkTextSecondary = Color(0xFFAAAAAA);

// Màu nút bấm và tương tác
const Color buttonPrimary = Color(0xFF9C27B0); // Màu nút chính
const Color buttonSecondary = Color(0xFF7986CB); // Màu nút phụ
const Color rippleColor = Color(0x1A9C27B0); // Màu hiệu ứng ripple
const Color focusColor = Color(0x339C27B0); // Màu khi focus
const Color hoverColor = Color(0x0F9C27B0); // Màu khi hover

// Màu disabled
const Color disabledButton = Color(0xFFBDBDBD);
const Color disabledText = Color(0xFF9E9E9E);
const Color disabledBackground = Color(0xFFF5F5F5);

// Màu đặc biệt cho các phần khác
const Color purpleHaze = Color(0xFF7E57C2); // Màu tím sương mù
const Color violetDream = Color(0xFF9575CD); // Màu tím mơ mộng
const Color royalPurple = Color(0xFF4527A0); // Màu tím hoàng gia
const Color orchid = Color(0xFFBA68C8); // Màu tím lan
const Color plum = Color(0xFF8E24AA); // Màu tím mận

// Màu dành cho bảng biểu và biểu đồ
const Color chartPurple1 = Color(0xFFAB47BC);
const Color chartPurple2 = Color(0xFF7B1FA2);
const Color chartPurple3 = Color(0xFF6A1B9A);
const Color chartAccent1 = Color(0xFFFFD54F);
const Color chartAccent2 = Color(0xFF66BB6A);
const Color chartAccent3 = Color(0xFF42A5F5);

// Màu cho shadow
const Color shadowLight = Color(0x1A000000);
const Color shadowMedium = Color(0x3D000000);
const Color shadowDark = Color(0x66000000);
// Định nghĩa các màu dùng chung cho cardItem
const basePink = Color(0xFFFF416C);
const darkerPink = Color(0xFFFF4B2B);
final fadedPink15 = basePink.withAlpha(38); // ~0.15 opacity
final fadedPink30 = basePink.withAlpha(76); // ~0.3
final fadedPink70 = basePink.withAlpha(178); // ~0.7
final fadedPink80 = basePink.withAlpha(204); // ~0.8
final fadedBlack4 = Colors.black.withAlpha(10); // ~0.04
final fadedBlue20 = Colors.blue.withAlpha(51); // ~0.2

// Màu dành cho notification
const Color notificationBadge = Color(0xFFF44336);
const Color notificationInfo = Color(0xFF03A9F4);
const Color notificationSuccess = Color(0xFF4CAF50);
const Color notificationWarning = Color(0xFFFF9800);
//Màu hồng cam
const Color primaryPink = Color(0xFFFF416C); // Màu hồng đậm (gradient và chữ số lượng)
const Color primaryOrange = Color(0xFFFF4B2B); // Màu cam đậm (gradient và bóng đổ)

class AppColors {
  static Color get selectedItemColor => accentColor;
  static Color get unselectedItemColor => Colors.grey;
  static Color get darkThemeIcons => Colors.white;

  // Bổ sung các màu cho AppColors
  static Color get primaryText => textPrimary;
  static Color get secondaryText => textSecondary;
  static Color get lightText => textLight;

  // Màu cho các trạng thái khác nhau
  static Color get activeState => primary;
  static Color get inactiveState => Colors.grey;
  static Color get hoverState => primaryLight;
  static Color get pressedState => primaryDark;

  // Màu dành cho giao diện người dùng
  static Color get appBarColor => primary;
  static Color get scaffoldBackground => background;
  static Color get cardBackground => surfaceLight;
  static Color get dialogBackground => Colors.white;
  static Color get drawerBackground => Colors.white;

  // Màu dành cho dark mode
  static Color get darkAppBarColor => darkPurple;
  static Color get darkScaffoldBackground => darkBackground;
  static Color get darkCardBackground => darkCard;
  static Color get darkDialogBackground => darkSurface;

  // Màu dành cho các thành phần khác
  static Color get inputBorderColor => border;
  static Color get inputFocusedBorderColor => primary;
  static Color get inputErrorBorderColor => error;
  static Color get switchActiveColor => primary;
  static Color get radioActiveColor => primary;
  static Color get checkboxActiveColor => primary;

  // Màu dành cho các thành phần đặc biệt
  static Color get splashColor => Colors.transparent;
  static Color get highlightColor => rippleColor;
  static Color get shimmerBaseColor => Colors.grey[300]!;
  static Color get shimmerHighlightColor => Colors.grey[100]!;

  // Màu dành cho BottomNavigationBar
  static Color get bottomNavBackground => Colors.white;
  static Color get bottomNavSelectedItem => accentColor;
  static Color get bottomNavUnselectedItem => Colors.grey;
}

// Bổ sung lớp chủ đề màu
class ThemeColors {
  // Chủ đề mặc định (light)
  static final Map<String, Color> light = {
    'primary': primary,
    'secondary': secondary,
    'accent': accent,
    'background': background,
    'card': surfaceLight,
    'text': textPrimary,
    'border': border,
    'icon': Colors.black87,
  };

  // Chủ đề tối (dark)
  static final Map<String, Color> dark = {
    'primary': primaryDark,
    'secondary': deepPurple,
    'accent': accentColor,
    'background': darkBackground,
    'card': darkCard,
    'text': darkTextPrimary,
    'border': Colors.grey[800]!,
    'icon': Colors.white70,
  };
}
