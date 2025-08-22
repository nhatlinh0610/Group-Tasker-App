import 'package:flutter/material.dart';

class QrGlowAnimation extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;

  const QrGlowAnimation({super.key, required this.animation, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withAlpha(10 + 20),
                spreadRadius: 5 + (animation.value * 5),
                blurRadius: 7 + (animation.value * 7),
                offset: Offset.zero,
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}
