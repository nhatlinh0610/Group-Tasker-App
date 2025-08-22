import 'package:flutter/material.dart';

import '../../core/service/firebase_auth_service.dart';

class BuildLoginRequiredState extends StatelessWidget {
  const BuildLoginRequiredState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock, color: Colors.grey, size: 64),
          const SizedBox(height: 16),
          const Text(
            'Bạn cần đăng nhập để quản lý nhóm',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              FirebaseAuthService().login(context);
            },
            icon: const Icon(Icons.login),
            label: const Text('Đăng nhập'),
          ),
        ],
      ),
    );
  }
}
