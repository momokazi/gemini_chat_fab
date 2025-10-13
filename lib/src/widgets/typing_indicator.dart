import 'package:flutter/material.dart';

class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _a1;
  late final Animation<double> _a2;
  late final Animation<double> _a3;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
    _a1 = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.6));
    _a2 = CurvedAnimation(parent: _controller, curve: const Interval(0.2, 0.8));
    _a3 = CurvedAnimation(parent: _controller, curve: const Interval(0.4, 1.0));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _dot(Animation<double> a, Color c) {
    return ScaleTransition(
      scale: a,
      child: Container(
        width: 8,
        height: 8,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _dot(_a1, c.withAlpha(230)), // 255 * 0.9 = 229.5 -> 230
        _dot(_a2, c.withAlpha(179)), // 255 * 0.7 = 178.5 -> 179
        _dot(_a3, c.withAlpha(128)), // 255 * 0.5 = 127.5 -> 128
      ],
    );
  }
}
