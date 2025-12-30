import 'dart:async';

import 'package:flutter/material.dart';

class SplashAnim extends StatefulWidget {
  final int duration;
  final int interval;
  final double size;
 
  const SplashAnim({super.key, required this.duration, required this.interval,required this.size});

  @override
  State<SplashAnim> createState() => _SplashAnimState();
}

class _SplashAnimState extends State<SplashAnim>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Timer timer;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.duration),
    );

  
    // repetir cada 2 segundos
    timer = Timer.periodic(Duration(seconds: widget.interval), (_) {
      controller.forward(from: 0);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        return Opacity(
          opacity: 1 - controller.value,
          child: Transform.scale(
            scale: controller.value * widget.size,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(140),
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}
