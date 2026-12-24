// Apps that still use Flutter's built-in Material library are supported, so this
// package stays on it for now. material_ui apps: see the README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// The round badge that represents the assistant.
class AssistantAvatar extends StatelessWidget {
  const AssistantAvatar({super.key, required this.size, required this.icon});

  final double size;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [scheme.primary, scheme.tertiary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: scheme.onPrimary, size: size * 0.52),
          child: icon,
        ),
      ),
    );
  }
}
