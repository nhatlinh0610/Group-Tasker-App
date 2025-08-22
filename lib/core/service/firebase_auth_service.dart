import '../../index.dart';

class FirebaseAuthService {
  final GoogleSignIn googleSignIn = GoogleSignIn();
  final FirebaseNotificationService firebaseNotificationService = FirebaseNotificationService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> login(BuildContext context) async {
    try {
      // 1. Đăng nhập bằng Google Sign-In
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        return;
      }

      // 2. Lấy thông tin xác thực từ Google
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 3. Đăng nhập vào Firebase
      final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        print('Đăng nhập thất bại');
        return;
      }
      final token = await firebaseNotificationService.fcmToken;
      final userRef = _firestore.collection('users').doc(user.uid);
      final userDoc = await userRef.get();

      List currentTokens = [];
      if (userDoc.exists && userDoc.data() != null && userDoc.data()!['fcmTokens'] != null) {
        currentTokens = userDoc.data()!['fcmTokens'] as List;
      }

      final alreadyExists = currentTokens.any((t) => t['token'] == token);

      if (!alreadyExists) {
        final now = DateTime.now();
        await userRef.set({
          'id': user.uid,
          'email': user.email ?? '',
          'avatar': user.photoURL ?? '',
          'createdAt': FieldValue.serverTimestamp(),
          'displayName': user.displayName ?? '',
          'fcmTokens': FieldValue.arrayUnion([
            {'token': token, 'createdAt': now},
          ]),
        }, SetOptions(merge: true));
      } else {}

      if (context.mounted) {
        context.read<GroupManagerCubit>().loadGroupList(keepAlive: true);
      }
    } catch (e) {
      if (context.mounted) {
        showErrorDialog(context, 'Đã xảy ra lỗi khi đăng nhập. Vui lòng thử lại sau.$e');
      }
    }
  }

  Future<void> logout(context) async {
    try {
      // await firebaseNotificationService.deleteFcmTokenFromServer();
      StreamManager().disposeAll();
      // 1. Ngắt kết nối Google Sign-In
      await googleSignIn.disconnect();
      await googleSignIn.signOut();
      // 3. Đăng xuất khỏi Firebase Authentication
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      showErrorDialog(context, 'Đã xảy ra lỗi khi đăng xuất. Vui lòng thử lại sau.$e');
    }
  }
}
