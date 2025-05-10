import '../../../index.dart';

class FirebaseAuthService {
  final GoogleSignIn googleSignIn = GoogleSignIn();

  Future<User?> login() async {
    final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

    if (googleUser == null) {
      // Người dùng hủy đăng nhập
      return null;
    }

    // Lấy thông tin xác thực từ Google
    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;
    final AuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // Đăng nhập vào Firebase với thông tin xác thực
    final UserCredential userCredential = await FirebaseAuth.instance
        .signInWithCredential(credential);
    final User? users = userCredential.user;

    if (users != null) {
      // Lưu thông tin người dùng vào Firestore
      // await _saveUserToFirestore(users);
      print(users.email);
    }

    return users;
  }

  Future<void> logout() async {
    try {
      // 1. Đăng xuất khỏi Google Sign-In
      final GoogleSignIn googleSignIn = GoogleSignIn();
      await googleSignIn.signOut();

      // 2. Đăng xuất khỏi Firebase Authentication
      await FirebaseAuth.instance.signOut();

      print("Đăng xuất thành công");
    } catch (e) {
      print("Lỗi khi đăng xuất: $e");
    }
  }
}
