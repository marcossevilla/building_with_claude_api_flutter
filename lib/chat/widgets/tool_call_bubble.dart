import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/app/app.dart';
import 'package:building_with_claude_api_flutter/chat/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ToolCallBubble extends StatelessWidget {
  const ToolCallBubble({required this.message, super.key});

  final InputMessage message;

  @visibleForTesting
  String friendlyName(String rawName) {
    final friendlyName = ToolCall.tryFromName(rawName)?.friendlyName;
    final defaultName = toBeginningOfSentenceCase(rawName.replaceAll('_', ' '));
    return friendlyName ?? defaultName;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final blocks = switch (message.content) {
      TextMessageContent(:final text) => [InputContentBlock.text(text)],
      BlocksMessageContent(:final blocks) => blocks,
    };
    final textBlocks = blocks.whereType<TextInputBlock>();
    final toolUseBlocks = blocks.whereType<ToolUseInputBlock>();

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (textBlocks.isNotEmpty) MessageBubble(message: message),
          ...toolUseBlocks.map(
            (block) => Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              color: colorScheme.surfaceContainerHigh,
              shape: RoundedRectangleBorder(
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 12,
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
                      friendlyName(block.name),
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
