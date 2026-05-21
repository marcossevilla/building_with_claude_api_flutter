import 'package:flutter/material.dart';

class ChatModeToggle extends StatelessWidget {
  const ChatModeToggle({
    required this.useLive,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  final bool useLive;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: useLive ? 'Live mode' : 'Normal mode',
      child: Switch(
        value: useLive,
        onChanged: enabled ? onChanged : null,
        thumbIcon: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Icon(Icons.bolt, size: 16);
          }
          return const Icon(Icons.offline_bolt, size: 16);
        }),
      ),
    );
  }
}
