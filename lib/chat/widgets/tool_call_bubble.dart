import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/chat/widgets/widgets.dart';
import 'package:flutter/material.dart';

class ToolCallBubble extends StatelessWidget {
  const ToolCallBubble({required this.message, super.key});

  final InputMessage message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final blocks = (message.content as BlocksMessageContent).blocks;
    final toolUseBlocks = blocks.whereType<ToolUseInputBlock>().toList();
    final textBlocks = blocks.whereType<TextInputBlock>().toList();

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (textBlocks.isNotEmpty) MessageBubble(message: message),
          ...toolUseBlocks.map(
            (block) => Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colorScheme.outlineVariant,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.build,
                    size: 16,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    friendlyToolName(block.name),
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String friendlyToolName(String name) {
    return switch (name) {
      'get_current_datetime' => 'Getting current date & time',
      'add_duration_to_datetime' => 'Calculating date & time',
      'set_reminder' => 'Setting a reminder',
      _ => name.replaceAll('_', ' '),
    };
  }
}
