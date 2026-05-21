import 'dart:async';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:intl/intl.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({required this.message, super.key});

  final InputMessage message;

  bool get isUser => message.role == MessageRole.user;

  String get text => switch (message.content) {
    TextMessageContent(:final text) => formatText(text),
    BlocksMessageContent(:final blocks) =>
      blocks
          .map(
            (b) => switch (b) {
              TextInputBlock(:final text) => formatText(text),
              _ => '',
            },
          )
          .where((s) => s.isNotEmpty)
          .join('\n'),
  };

  String formatText(String raw) {
    return raw.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  }

  String friendlyToolName(ToolCall toolCall) {
    return switch (toolCall) {
      ToolCall.setReminder => 'Setting a reminder',
      ToolCall.getCurrentDatetime => 'Getting current date & time',
      ToolCall.addDurationToDatetime => 'Calculating date & time',
      _ => toBeginningOfSentenceCase(toolCall.name.replaceAll('_', ' ')),
    };
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(maxWidth: size.width * .75),
        decoration: BoxDecoration(
          color: isUser ? colorScheme.primary : colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: isUser
            ? Text(
                text,
                style: TextStyle(color: colorScheme.onPrimary),
              )
            : MarkdownBody(
                data: text,
                styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                    .copyWith(
                      p: TextStyle(color: colorScheme.onSecondaryContainer),
                      h1: TextStyle(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                      h2: TextStyle(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                      h3: TextStyle(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                      strong: TextStyle(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                      em: TextStyle(
                        color: colorScheme.onSecondaryContainer,
                        fontStyle: FontStyle.italic,
                      ),
                      code: TextStyle(
                        color: colorScheme.onSecondaryContainer,
                        backgroundColor: colorScheme.secondaryContainer
                            .withValues(alpha: 0.5),
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                      codeblockDecoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: colorScheme.outlineVariant,
                        ),
                      ),
                      blockquoteDecoration: BoxDecoration(
                        color: colorScheme.secondaryContainer.withValues(
                          alpha: 0.5,
                        ),
                        border: Border(
                          left: BorderSide(
                            color: colorScheme.primary,
                            width: 4,
                          ),
                        ),
                      ),
                    ),
              ),
      ),
    );
  }
}

extension InputMessageX on InputMessage {
  bool get isToolResultMessage {
    if (content is BlocksMessageContent) {
      final blocks = (content as BlocksMessageContent).blocks;
      return blocks.isNotEmpty &&
          blocks.every((b) => b is ToolResultInputBlock);
    }
    return false;
  }

  bool get hasToolUseBlocks {
    if (content is BlocksMessageContent) {
      return (content as BlocksMessageContent).blocks.any(
        (b) => b is ToolUseInputBlock,
      );
    }
    return false;
  }
}

extension ScrollControllerX on ScrollController {
  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (hasClients) {
        unawaited(
          animateTo(
            position.maxScrollExtent,
            curve: Curves.easeOut,
            duration: const Duration(milliseconds: 300),
          ),
        );
      }
    });
  }
}
