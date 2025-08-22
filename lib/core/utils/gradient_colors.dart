// Định nghĩa gradient màu tím
import 'package:flutter/material.dart';

import 'colors.dart';

final LinearGradient avatarCardDark = LinearGradient(
  colors: [
    const Color(0xFF3C3F58), // Tím than đậm, giữ cảm giác "tím" như bản gốc
    const Color(0xFF1E2A47), // Xanh đậm pha tím, tương phản vừa phải
  ],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

final LinearGradient buttonGradient = LinearGradient(
  colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
LinearGradient emptySateGradient = const LinearGradient(
  colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
// 17. Gradient Midnight City (Thành phố nửa đêm)
LinearGradient midnightCityGradient = const LinearGradient(
  colors: [Color(0xFF232526), Color(0xFF414345)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);
final LinearGradient phaseGradient1 = const LinearGradient(
  colors: [
    Color(0xFFF2FCF9), // mint cực nhạt
    Color(0xFFE6EAF8), // periwinkle nhạt
  ],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
// Gradient hồng-cam
const LinearGradient actionBarGradient = LinearGradient(
  colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
const LinearGradient dialogGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [backgroundStart, backgroundEnd],
);
// AppBar Gradient
//////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////
final LinearGradient appBarGradient1 = LinearGradient(
  colors: [Color(0xFF00C9FF), Color(0xFF92FE9D)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Scaffold Background
final LinearGradient scaffoldGradient1 = LinearGradient(
  colors: [Color(0xFFE0C3FC), Color(0xFF8EC5FC)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

// Card Item Gradient
final LinearGradient cardItemGradient1 = LinearGradient(
  colors: [Color(0xFFFFDEE9), Color(0xFFB5FFFC)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Drawer / Section Gradient
final LinearGradient drawerGradient1 = LinearGradient(
  colors: [Color(0xFFA18CD1), Color(0xFFFBC2EB)],
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
);

// Bottom Navigation Background
final LinearGradient bottomNavGradient1 = LinearGradient(
  colors: [Color(0xFF43C6AC), Color(0xFFF8FFAE)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

//////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////
final LinearGradient appBarGradient2 = LinearGradient(
  colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Scaffold Background
final LinearGradient scaffoldGradient2 = LinearGradient(
  colors: [Color(0xFF3E5151), Color(0xFFDECBA4)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

// Card Item Gradient
final LinearGradient cardItemGradient2 = LinearGradient(
  colors: [Color(0xFFFBD3E9), Color(0xFFBB377D)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Drawer / Section Gradient
final LinearGradient drawerGradient2 = LinearGradient(
  colors: [Color(0xFF1D4350), Color(0xFFA43931)],
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
);

// Bottom Navigation Background
final LinearGradient bottomNavGradient2 = LinearGradient(
  colors: [Color(0xFF2C3E50), Color(0xFFFD746C)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);
//////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////
// AppBar Gradient
final LinearGradient appBarGradient3 = LinearGradient(
  colors: [Color(0xFFFFE0B2), Color(0xFFFFCCBC)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Scaffold Background
final LinearGradient scaffoldGradient3 = LinearGradient(
  colors: [Color(0xFFFFFDE4), Color(0xFFFDCB82)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

// Card Item Gradient
final LinearGradient cardItemGradient3 = LinearGradient(
  colors: [Color(0xFFFFF1EB), Color(0xFFACE0F9)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Drawer / Section Gradient
final LinearGradient drawerGradient3 = LinearGradient(
  colors: [Color(0xFFFFD194), Color(0xFFD1913C)],
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
);

// Bottom Navigation Background
final LinearGradient bottomNavGradient3 = LinearGradient(
  colors: [Color(0xFFFDFCFB), Color(0xFFE2D1C3)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);
// AppBar Gradient - tím pastel sáng
final LinearGradient appBarGradientViolet = LinearGradient(
  colors: [Color(0xFFE0BBE4), Color(0xFFD291BC)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Scaffold Background - tím nhạt nền nhẹ
final LinearGradient scaffoldGradientViolet = LinearGradient(
  colors: [Color(0xFFF3E5F5), Color(0xFFFDEFF9)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

// Card Item Gradient - ánh tím hồng mềm mại
final LinearGradient cardItemGradientViolet = LinearGradient(
  colors: [Color(0xFFFBC2EB), Color(0xFFA6C1EE)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Drawer / Section Gradient - tím sương khói nhẹ
final LinearGradient drawerGradientViolet = LinearGradient(
  colors: [Color(0xFFD4A5A5), Color(0xFFEACCF6)],
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
);

// Bottom Navigation Background - tím xanh pastel
final LinearGradient bottomNavGradientViolet = LinearGradient(
  colors: [Color(0xFFC2FFD8), Color(0xFF9C9EFE)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);
//////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////
// AppBar Gradient – xanh thiên thanh nhạt
final LinearGradient appBarGradientBlue = LinearGradient(
  colors: [Color(0xFFB2EBF2), Color(0xFF81D4FA)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Scaffold Background – xanh lam pastel siêu dịu light mode
final LinearGradient scaffoldGradientBlueSofter = LinearGradient(
  colors: [
    Color(0xFFDBEDFA), // Đậm hơn 0xFFE3F2FD khoảng 5%
    Color(0xFFE8F3FC), // Đậm hơn 0xFFF0F9FF khoảng 5%
  ],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

// Scaffold Background – darkmode
final LinearGradient scaffoldGradientDarkMode = LinearGradient(
  colors: [Color(0xFF4A6572), Color(0xFF2A3D47)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

// Card Item Gradient – xanh sương khói pha tím
final LinearGradient cardItemGradientBlue = LinearGradient(
  colors: [Color(0xFFCFDEF3), Color(0xFFE0EAFC)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
final LinearGradient cardItemGradientBlueDark = LinearGradient(
  colors: [Color(0xFF1E2A47), Color(0xFF2C3E66)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
// Drawer / Section Gradient – xanh lam đậm chuyển sáng
final LinearGradient drawerGradientBlue = LinearGradient(
  colors: [Color(0xFF89F7FE), Color(0xFF66A6FF)],
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
);

// Bottom Navigation Background – ánh xanh bạc và xanh xám
final LinearGradient bottomNavGradientBlue = LinearGradient(
  colors: [Color(0xFFC9D6FF), Color(0xFFE2E2E2)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

// Class tạo các Gradient tiện lợi để sử dụng
class AppGradients {
  static LinearGradient get appBar => appBarGradientBlue;
  static LinearGradient get avatarLightMode => drawerGradientBlue;
  static LinearGradient get avatarDarkMode => avatarCardDark;
  static LinearGradient get emptyState => emptySateGradient;

  static LinearGradient get cardItemDarkMode => cardItemGradientBlue;
  static LinearGradient get cardItemLightMode => cardItemGradientBlueDark;
  static LinearGradient get backGroundLightMode => scaffoldGradientBlueSofter;
  static LinearGradient get backGroundDarkMode => scaffoldGradientDarkMode;
  static LinearGradient get button => buttonGradient;
  static LinearGradient get actionBar => actionBarGradient;
  static LinearGradient get dialog => dialogGradient;
}
