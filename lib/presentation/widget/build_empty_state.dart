import 'package:flutter/material.dart';

class BuildEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final ThemeData theme;
  final VoidCallback? showDialog;

  const BuildEmptyState({
    super.key,
    required this.theme,
    this.showDialog,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: theme.primaryColor, size: 64),
          ),
          const SizedBox(height: 24),
          Text(
            'Chưa có $title nào được thêm',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            'Tạo $title đầu tiên của bạn để bắt đầu',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: showDialog,
            icon: const Icon(Icons.add),
            label: Text('Thêm $title mới'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
