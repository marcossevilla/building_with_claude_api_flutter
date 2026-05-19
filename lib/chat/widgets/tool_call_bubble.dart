import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/chat/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ToolCallBubble extends StatelessWidget {
  const ToolCallBubble({required this.message, super.key});

  final InputMessage message;

  /// A user-friendly name for this tool, used in the UI.
  String friendlyToolName(ToolCall toolCall) {
    return switch (toolCall) {
      ToolCall.getCurrentDatetime => 'Getting current date & time',
      ToolCall.addDurationToDatetime => 'Calculating date & time',
      ToolCall.setReminder => 'Setting a reminder',
      _ => toBeginningOfSentenceCase(toolCall.name.replaceAll('_', ' ')),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final blocks = switch (message.content) {
      TextMessageContent(:final text) => [InputContentBlock.text(text)],
      BlocksMessageContent(:final blocks) => blocks,
    };
    final textBlocks = blocks.whereType<TextInputBlock>().toList();
    final toolUseBlocks = blocks.whereType<ToolUseInputBlock>().toList();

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
                    friendlyToolName(ToolCall.tryFromName(block.name)),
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
}
