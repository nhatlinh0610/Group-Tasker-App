//frontend/lib/views/login/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:lvtn/bloc/auth/auth_cubit.dart';
import 'package:lvtn/bloc/auth/auth_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>[
      'email', // Cung cấp quyền truy cập email
      'https://www.googleapis.com/auth/contacts.readonly',
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Đăng nhập')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _emailCtrl, decoration: InputDecoration(labelText: 'Email')),
            SizedBox(height: 16),
            TextField(controller: _passCtrl, decoration: InputDecoration(labelText: 'Mật khẩu'), obscureText: true),
            SizedBox(height: 32),
            BlocConsumer<AuthCubit, AuthState>(
              listener: (context, state) async {
                if (state is AuthAuthenticated) {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('token', state.token);
                  // DEBUG
                  print("TOKEN ĐĂNG NHẬP: ${state.token}");
                  // Chuyển sang màn hình home
                  Navigator.of(context, rootNavigator: true).pushReplacementNamed('/home');
                }
                if (state is AuthError) {
                  // Hiển thị thông báo lỗi khi đăng nhập không thành công
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Tài khoản hoặc mật khẩu không đúng')));
                }
              },
              builder: (context, state) {
                if (state is AuthLoading) {
                  return CircularProgressIndicator();
                }
                return ElevatedButton(
                  onPressed: () {
                    context.read<AuthCubit>().login(_emailCtrl.text.trim(), _passCtrl.text.trim());
                  },
                  child: Text('Đăng nhập', style: TextStyle(color: Colors.pinkAccent)),
                );
              },
            ),
            SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/register'); // Chuyển đến màn hình đăng ký
              },
              child: Text('Chưa có tài khoản? Đăng ký ngay', style: TextStyle(color: Colors.pinkAccent)),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () async {
                await _signInWithGoogle(); // Đăng nhập bằng Google
              },
              icon: Icon(Icons.login, color: Colors.pinkAccent),
              label: Text('Đăng nhập với Google', style: TextStyle(color: Colors.pinkAccent)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // Người dùng hủy đăng nhập
        return;
      }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;
      final String? accessToken = googleAuth.accessToken;

      if (idToken != null) {
        // Tiến hành đăng nhập với Google
        await context.read<AuthCubit>().loginWithGoogle(idToken);
      }
    } catch (e) {
      print('Đăng nhập Google thất bại: $e');
    }
  }
}
