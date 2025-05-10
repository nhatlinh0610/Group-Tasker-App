import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/models/tasks.dart';
import '../task_manager_screen.dart';

// các tasks con trong tasks manager screen
class BuildTaskItem {
  Widget buildTaskItem(
    ViewMode viewMode,
    Tasks task,
    bool checked,
    bool fix,
    void Function(bool?) onCheckboxChanged,
  ) {
    final timeFormatter = DateFormat('HH:mm dd/M/yyyy');
    final formattedTime = timeFormatter.format(task.created_at!);
    return Padding(
      padding: viewMode.index == 1 ? EdgeInsets.all(8.0) : EdgeInsets.all(0),
      child: Stack(
        children: [
          Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  if (fix)
                    Positioned(
                      top: 5,
                      right: 0,
                      child: Checkbox(
                        value: checked,
                        onChanged: onCheckboxChanged,
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, 16, fix ? 32 : 16, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                task.title,
                                softWrap: true,
                                maxLines: 3,
                                style: const TextStyle(
                                  fontSize: 16,
                                  overflow: TextOverflow.fade,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                                overflow: TextOverflow.visible,
                              ),
                              Text(
                                formattedTime,
                                style: TextStyle(
                                  fontSize: 8,
                                  height: 1.5,
                                  color: Colors.grey[800],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Overlay cho task đã hết hạn
        ],
      ),
    );
  }
}
