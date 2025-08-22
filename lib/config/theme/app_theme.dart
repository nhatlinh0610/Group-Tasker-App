import '../../../index.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData.light().copyWith(
    brightness: Brightness.light,
    primaryColor: primary,
    primaryColorLight: primaryLight,
    primaryColorDark: primaryDark,
    scaffoldBackgroundColor: Colors.transparent,
    cardColor: surfaceLight,
    shadowColor: shadowLight,

    // Màu accent
    colorScheme: ColorScheme.light(
      primary: primary,
      primaryContainer: primaryLight,
      secondary: secondary,
      secondaryContainer: palePurple,
      surface: surfaceLight,
      error: error,
      onPrimary: textOnPrimary,
      onSecondary: Colors.white,
      onSurface: textPrimary,
      onError: Colors.white,
      brightness: Brightness.light,
    ),

    // Text theme
    textTheme: GoogleFonts.robotoTextTheme().apply(
      bodyColor: textPrimary,
      displayColor: textPrimary,
      fontFamily: 'Poppins',
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonPrimary,
        foregroundColor: Colors.white,
        elevation: 8,
        shadowColor: primaryColor.withAlpha(50),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: TextStyle(fontFamily: 'Poppins', fontSize: 12, letterSpacing: 0.5),
      ),
    ),

    // Icon theme
    iconTheme: IconThemeData(color: accentColor, size: 24),

    // AppBar theme
    appBarTheme: AppBarTheme(
      backgroundColor: primary,
      elevation: 0,
      titleTextStyle: TextStyle(
        overflow: TextOverflow.ellipsis,
        shadows: [
          Shadow(
            color: Color(0xFFD6C6FF), // Hiệu ứng kim tuyến nhẹ
            offset: Offset(1, 1),
            blurRadius: 2,
          ),
        ],
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: Colors.white, size: 24),
    ),

    // Floating Action Button
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: buttonPrimary,
      foregroundColor: Colors.white,
      splashColor: rippleColor,
    ),
    checkboxTheme: CheckboxThemeData(
      // Thay đổi: MaterialStateProperty -> WidgetStateProperty
      // Thay đổi: MaterialState -> WidgetState
      fillColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.disabled)) {
          return Colors.grey[700]!;
        }
        if (states.contains(WidgetState.selected)) {
          return primary;
        }
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(Colors.black),
      side: BorderSide(color: Colors.grey[500]!),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    // Input decoration
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w500, fontSize: 16),
      filled: true,
      fillColor: cardColor.withAlpha(179), // tương đương với opacity 0.7
      prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 32),
      contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16), // giảm padding
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primaryColor.withAlpha(77), width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: accentColor, width: 2),
      ),
    ),
    // Outlined Button theme
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: accentPurple,
        side: BorderSide(color: accentPurple),
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: TextStyle(
          fontFamily: 'Poppins', // Font hiện đại, tùy chọn
          fontSize: 12,
          letterSpacing: 0.5,
        ),
      ),
    ),

    // Progress Indicator theme
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: primary,
      // Thay đổi: withOpacity -> withAlpha
      linearTrackColor: primaryLight.withAlpha(77), // opacity 0.3 -> alpha ~77
      circularTrackColor: primaryLight.withAlpha(77), // opacity 0.3 -> alpha ~77
    ),

    // Tab Bar theme
    tabBarTheme: TabBarThemeData(
      labelColor: accentColor,
      unselectedLabelColor: textSecondary,
      indicator: UnderlineTabIndicator(borderSide: BorderSide(color: accentColor, width: 2)),
      labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Color(0xFFCFDEF3),
      selectedItemColor: AppColors.bottomNavSelectedItem,
      unselectedItemColor: AppColors.unselectedItemColor,
      selectedIconTheme: IconThemeData(size: 28),
      unselectedIconTheme: IconThemeData(size: 24),
      showSelectedLabels: true,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
    ),
    // Divider theme
    dividerTheme: DividerThemeData(color: divider, thickness: 1, space: 16),

    // Material definitions
    splashColor: Colors.white.withAlpha(20),
    highlightColor: Colors.white.withAlpha(10),
    hoverColor: hoverColor,
    splashFactory: InkRipple.splashFactory,
  );

  static ThemeData darkTheme = ThemeData.dark().copyWith(
    brightness: Brightness.dark, // Giao diện tối
    primaryColorLight: primary, // Màu chính sáng (cho nền, tiêu đề sáng...)
    scaffoldBackgroundColor: Colors.transparent, // Nền của Scaffold trong suốt
    shadowColor: shadowMedium, // Màu của bóng đổ
    // Thiết lập bộ màu tổng thể cho giao diện tối
    colorScheme: ColorScheme.dark(
      primary: primary, // Màu chính (ví dụ: nút, icon nổi bật)
      primaryContainer:
          darkPurple, // Màu nền của vùng liên quan đến primary (ví dụ: card nền chính)
      secondary: secondary, // Màu phụ (accent), tạo điểm nhấn khác với primary
      secondaryContainer: deepPurple, // Màu nền của các vùng liên quan đến secondary
      error: error, // Màu dùng cho thông báo lỗi
      onPrimary: Colors.white, // Màu chữ/icon hiển thị trên nền primary (trắng để dễ nhìn)
      onSecondary: Colors.white, // Màu chữ/icon hiển thị trên nền secondary
      onError: Colors.white, // Màu chữ/icon hiển thị trên nền lỗi (thường là trắng)
      brightness: Brightness.dark, // Xác định đây là giao diện tối
    ),

    // Text theme
    textTheme: GoogleFonts.robotoTextTheme(
      ThemeData.dark().textTheme,
    ).apply(bodyColor: darkTextPrimary, displayColor: darkTextPrimary, fontFamily: 'Poppins'),

    // Icon theme
    iconTheme: IconThemeData(color: Colors.grey[300], size: 24),

    // AppBar theme
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.black54,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white,
        overflow: TextOverflow.visible,
        fontSize: 22, // Tăng nhẹ kích thước chữ
        fontWeight: FontWeight.w900, // Chữ đậm hơn
        fontFamily: 'Poppins', // Font hiện đại, tùy chọn
      ),

      iconTheme: IconThemeData(color: Colors.white, size: 24),
    ),

    // Bottom Navigation Bar
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF4A6572),
      selectedItemColor: AppColors.bottomNavSelectedItem,
      unselectedItemColor: AppColors.unselectedItemColor,
      selectedIconTheme: IconThemeData(size: 28),
      unselectedIconTheme: IconThemeData(size: 24),
      showSelectedLabels: true,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
    ),

    // Input decoration
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w500, fontSize: 16),
      filled: true,
      fillColor: cardColor.withAlpha(179), // opacity 0.7 -> alpha ~179
      prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 32),
      contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primaryColor.withAlpha(77), width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: accentColor, width: 2),
      ),
    ),

    // Button theme
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonPrimary,
        foregroundColor: Colors.white,
        elevation: 8,
        shadowColor: primaryColor.withAlpha(50),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: TextStyle(fontFamily: 'Poppins', fontSize: 12, letterSpacing: 0.5),
      ),
    ),

    // Outlined Button theme
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: accentPurple,
        side: BorderSide(color: accentPurple),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: TextStyle(
          fontSize: 12,
          letterSpacing: 0.5,
          fontFamily: 'Poppins', // Font hiện đại, tùy chọn
        ),
      ),
    ),

    // Checkbox theme
    checkboxTheme: CheckboxThemeData(
      // Thay đổi: MaterialStateProperty -> WidgetStateProperty
      // Thay đổi: MaterialState -> WidgetState
      fillColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.disabled)) {
          return Colors.grey[700]!;
        }
        if (states.contains(WidgetState.selected)) {
          return primary;
        }
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(Colors.black),
      side: BorderSide(color: Colors.grey[500]!),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),

    // Progress Indicator theme
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: primary,
      linearTrackColor: Colors.grey[800],
      circularTrackColor: Colors.grey[800],
    ),

    // Tab Bar theme
    tabBarTheme: TabBarThemeData(
      labelColor: accentColor,
      unselectedLabelColor: darkTextSecondary,
      indicator: UnderlineTabIndicator(borderSide: BorderSide(color: accentColor, width: 2)),
      labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
    ),

    // Divider theme
    dividerTheme: DividerThemeData(color: Colors.grey[800], thickness: 1, space: 16),
    // Tooltip theme
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: Colors.grey[700], borderRadius: BorderRadius.circular(8)),
      textStyle: TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontFamily: 'Poppins', // Font hiện đại, tùy chọn
      ),
    ),

    // Material definitions
    splashColor: rippleColor,
    // Thay đổi: withOpacity -> withAlpha
    highlightColor: focusColor.withAlpha(128), // opacity 0.5 -> alpha ~128
    hoverColor: hoverColor.withAlpha(77), // opacity 0.3 -> alpha ~77
    splashFactory: InkRipple.splashFactory,
  );

  // Tùy chỉnh kích thước chữ
  static ThemeData adjustFontSize(ThemeData theme, double factor) {
    TextTheme adjustTextTheme(TextTheme textTheme) {
      return textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          fontSize: textTheme.displayLarge!.fontSize! * factor,
        ),
        displayMedium: textTheme.displayMedium?.copyWith(
          fontSize: textTheme.displayMedium!.fontSize! * factor,
        ),
        displaySmall: textTheme.displaySmall?.copyWith(
          fontSize: textTheme.displaySmall!.fontSize! * factor,
        ),
        headlineLarge: textTheme.headlineLarge?.copyWith(
          fontSize: textTheme.headlineLarge!.fontSize! * factor,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontSize: textTheme.headlineMedium!.fontSize! * factor,
        ),
        headlineSmall: textTheme.headlineSmall?.copyWith(
          fontSize: textTheme.headlineSmall!.fontSize! * factor,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          fontSize: textTheme.titleLarge!.fontSize! * factor,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontSize: textTheme.titleMedium!.fontSize! * factor,
        ),
        titleSmall: textTheme.titleSmall?.copyWith(
          fontSize: textTheme.titleSmall!.fontSize! * factor,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(fontSize: textTheme.bodyLarge!.fontSize! * factor),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          fontSize: textTheme.bodyMedium!.fontSize! * factor,
        ),
        bodySmall: textTheme.bodySmall?.copyWith(fontSize: textTheme.bodySmall!.fontSize! * factor),
        labelLarge: textTheme.labelLarge?.copyWith(
          fontSize: textTheme.labelLarge!.fontSize! * factor,
        ),
        labelMedium: textTheme.labelMedium?.copyWith(
          fontSize: textTheme.labelMedium!.fontSize! * factor,
        ),
        labelSmall: textTheme.labelSmall?.copyWith(
          fontSize: textTheme.labelSmall!.fontSize! * factor,
        ),
      );
    }

    return theme.copyWith(
      textTheme: adjustTextTheme(theme.textTheme),
      primaryTextTheme: adjustTextTheme(theme.primaryTextTheme),
    );
  }
}
