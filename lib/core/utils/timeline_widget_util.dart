import 'package:flutter/material.dart';

import 'curvelLine_painter.dart';

// TimelineWidget
class TimelineWidget extends StatelessWidget {
  final Widget? customWidget;
  final bool isLast;
  final double customWidgetHeight;
  final double lineWidth;
  final Color lineColor;
  const TimelineWidget({
    Key? key,
    this.customWidget,
    this.isLast = false,
    required this.customWidgetHeight,
    required this.lineWidth,
    required this.lineColor,
  }) : super(key: key);

  Widget _buildNodeWithConnector({bool isLastItem = false}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Có customWidget: Đường dọc dài bằng chiều cao mặc định
        if (isLastItem == false && customWidget != null)
          Positioned(
            left: -1.5, // Căn giữa với đường ngang
            top: 0,
            height: customWidgetHeight + customWidgetHeight * 0.4,
            child: Container(width: lineWidth, color: lineColor),
          ),

        // Nội dung của node
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CustomPaint(
                size: Size(
                  customWidgetHeight / 4,
                  customWidgetHeight,
                ), // Kích thước cho đường cong
                painter: CurvedLinePainter(
                  customWidgetHeight: customWidgetHeight / 2,
                  color: lineColor,
                  strokeWidth: lineWidth,
                ),
              ),
              if (customWidget != null) customWidget!,
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [_buildNodeWithConnector(isLastItem: isLast)]);
  }
}
