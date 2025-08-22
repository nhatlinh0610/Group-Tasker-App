import '../../index.dart';

void navigateTo(
  BuildContext context,
  Widget screen, {
  Function()? function, // đổi thành Function()
}) {
  Navigator.push(context, MaterialPageRoute(builder: (context) => screen)).then((_) {
    if (function != null) function(); // gọi callback sau khi trở lại
  });
}

void closeScreen(BuildContext context) {
  Navigator.pop(context);
}
