import 'dart:math' as math;

// Apps that still use Flutter's built-in Material library are supported, so this
// package stays on it for now. material_ui apps: see the README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Three pulsing dots shown while a reply is being written.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key, required this.label});

  /// Read by screen readers.
  final String label;

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.stop();
    } else if (!_animation.isAnimating) {
      _animation.repeat();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  /// Each dot lights up a little after the previous one, followed by a pause.
  double _opacity(int index) {
    final time = (_animation.value - index * 0.15) % 1.0;
    final pulse = time < 0.6 ? math.sin(time / 0.6 * math.pi) : 0.0;
    return 0.3 + 0.7 * pulse;
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: widget.label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) =>
                    Opacity(opacity: _opacity(i), child: child),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
