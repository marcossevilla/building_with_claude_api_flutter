import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:flutter/material.dart';

class ToolResultBubble extends StatelessWidget {
  const ToolResultBubble({required this.messageContent, super.key});

  final MessageContent messageContent;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (messageContent is! BlocksMessageContent) return const SizedBox.shrink();

    final content = messageContent as BlocksMessageContent;

    final resultBlocks = content.blocks
        .whereType<ToolResultInputBlock>()
        .toList();

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...resultBlocks.map((block) {
            final text =
                block.content
                    ?.whereType<ToolResultTextContent>()
                    .map((c) => c.text)
                    .join('\n') ??
                '';

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colorScheme.outlineVariant,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: colorScheme.tertiary,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      text,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
