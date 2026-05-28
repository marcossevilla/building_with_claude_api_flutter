import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/app/app.dart';
import 'package:building_with_claude_api_flutter/chat/widgets/tool_step_card.dart';
import 'package:flutter/material.dart';

class ToolResultBubble extends StatelessWidget {
  const ToolResultBubble({required this.messageContent, super.key});

  final MessageContent messageContent;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    if (messageContent is! BlocksMessageContent) return const SizedBox.shrink();

    final content = messageContent as BlocksMessageContent;

    final resultBlocks = content.blocks
        .whereType<ToolResultInputBlock>()
        .toList();

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...resultBlocks.map((block) {
            final text =
                block.content
                    ?.whereType<ToolResultTextContent>()
                    .map((c) => c.text)
                    .join('\n') ??
                '';

            return ToolStepCard(
              icon: Icons.check_circle_outline,
              label: text,
              iconColor: colorScheme.tertiary,
              cardColor: colorScheme.surfaceContainerLow,
            );
          }),
        ],
      ),
    );
  }
}
