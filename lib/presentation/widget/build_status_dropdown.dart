import 'package:flutter/material.dart';

class BuildStatusDropdown extends StatelessWidget {
  final List<String> statusList;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final int completedCount;
  final int pendingCount;

  const BuildStatusDropdown({
    super.key,
    required this.statusList,
    required this.selectedIndex,
    required this.onChanged,
    required this.completedCount,
    required this.pendingCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                'Lọc theo trạng thái:',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 1),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: selectedIndex,
                    onChanged: (int? newIndex) {
                      if (newIndex != null) onChanged(newIndex);
                    },
                    icon: Icon(Icons.keyboard_arrow_down, size: 14),
                    borderRadius: BorderRadius.circular(6),
                    dropdownColor: Colors.white,
                    isDense: true,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
                    items: List.generate(statusList.length, (index) {
                      return DropdownMenuItem<int>(
                        value: index,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _getStatusIcon(index),
                            const SizedBox(width: 8),
                            Text(
                              statusList[index],
                              style: TextStyle(color: Colors.black, fontSize: 10),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ),

              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.green.shade200, width: 0.5),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$completedCount',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade700,
                      ),
                    ),
                    Text(
                      'Đã làm',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w400,
                        color: Colors.green.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.orange.shade200, width: 0.5),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$pendingCount',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade700,
                      ),
                    ),
                    Text(
                      'Chưa làm',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w400,
                        color: Colors.orange.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _getStatusIcon(int index) {
    switch (index) {
      case 0:
        return Icon(Icons.list, color: Colors.grey.shade500, size: 12);
      case 1:
        return Icon(Icons.check_circle_outline, color: Colors.green.shade600, size: 12);
      default:
        return Icon(Icons.circle, color: Colors.grey.shade500, size: 12);
    }
  }
}
