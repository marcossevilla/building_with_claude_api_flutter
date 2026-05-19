import 'package:flutter/material.dart';

class ChatModeToggle extends StatelessWidget {
  const ChatModeToggle({
    required this.useLive,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  /// Whether live (streaming) mode is currently active.
  final bool useLive;

  /// Called when the user taps the switch.
  final VoidCallback onChanged;

  /// When `false` the switch is greyed out and non-interactive (e.g. while a
  /// request is in flight).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: useLive ? 'Live mode' : 'Normal mode',
      child: Switch(
        value: useLive,
        onChanged: enabled ? (_) => onChanged() : null,
        thumbIcon: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Icon(Icons.stream, size: 16);
          }
          return const Icon(Icons.bolt, size: 16);
        }),
      ),
    );
  }
}
