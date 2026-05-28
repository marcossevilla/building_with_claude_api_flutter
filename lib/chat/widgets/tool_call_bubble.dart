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
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (textBlocks.isNotEmpty) MessageBubble(message: message),
          ...toolUseBlocks.map(
            (block) => ToolStepCard(
              icon: Icons.build,
              label: friendlyName(block.name),
              iconColor: colorScheme.primary,
              cardColor: colorScheme.surfaceContainerHigh,
            ),
          ),
        ],
      ),
    );
  }
}
