import 'dart:ui';

import 'package:flutter/material.dart';

class OptionItem {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  OptionItem({required this.icon, required this.title, required this.color, required this.onTap});
}

class ReusableOptionsDialog extends StatelessWidget {
  final List<OptionItem> options;
  final bool isDarkMode;
  final String? cancelText;

  const ReusableOptionsDialog({
    super.key,
    required this.options,
    required this.isDarkMode,
    this.cancelText = 'Hủy',
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: _dialogDecoration(isDarkMode),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...options.asMap().entries.map((entry) {
                  final index = entry.key;
                  final option = entry.value;
                  return Column(
                    children: [
                      _buildMenuOption(
                        icon: option.icon,
                        title: option.title,
                        color: option.color,
                        onTap: option.onTap,
                        isDarkMode: isDarkMode,
                      ),
                      if (index < options.length - 1) const SizedBox(height: 16),
                    ],
                  );
                }).toList(),
                const SizedBox(height: 20),
                _buildCancelButton(context, isDarkMode),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _dialogDecoration(bool isDarkMode) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors:
            isDarkMode
                ? [const Color(0xFF2D3748).withAlpha(242), const Color(0xFF1A202C).withAlpha(242)]
                : [Colors.white.withAlpha(242), const Color(0xFFF7FAFC).withAlpha(242)],
      ),
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(color: Colors.black26, blurRadius: 30, offset: const Offset(0, 10)),
        BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5)),
      ],
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    required bool isDarkMode,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withAlpha(10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(30)),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color.withAlpha(80), color]),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: color.withAlpha(30), blurRadius: 8, offset: const Offset(0, 2)),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.white : Colors.grey[800],
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: isDarkMode ? Colors.white30 : Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCancelButton(BuildContext context, bool isDarkMode) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey.withAlpha(20) : Colors.grey.withAlpha(10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDarkMode ? Colors.grey.withAlpha(30) : Colors.grey.withAlpha(20),
          ),
        ),
        child: Text(
          cancelText ?? 'Hủy',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: isDarkMode ? Colors.white70 : Colors.grey[600],
          ),
        ),
      ),
    );
  }

  /// Helper method để hiển thị dialogs dễ dàng hơn
  static Future<void> show({
    required BuildContext context,
    required List<OptionItem> options,
    required bool isDarkMode,
    String? cancelText,
  }) {
    return showDialog(
      context: context,
      builder:
          (context) => ReusableOptionsDialog(
            options: options,
            isDarkMode: isDarkMode,
            cancelText: cancelText,
          ),
    );
  }
}
