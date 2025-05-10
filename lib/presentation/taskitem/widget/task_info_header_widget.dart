import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/models/tasks.dart';

class TaskInfoHeaderWidget extends StatelessWidget {
  final Tasks tasks;

  const TaskInfoHeaderWidget(this.tasks, {super.key});

  @override
  Widget build(BuildContext context) {
    // Định dạng thời gian hiển thị
    final timeFormatter = DateFormat('HH:mm dd/M/yyyy');
    final formattedTime = timeFormatter.format(
      tasks.created_at ?? DateTime.now(),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Text(
            formattedTime,
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
          Text(' | ', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          Text(
            'trạng thái: ${tasks.status}',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }
}
