import 'dart:async';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

/// Renders the in-progress assistant reply while a live stream is active.
///
/// Shows [text] rendered as Markdown with an animated blinking cursor
/// appended, so the user gets a clear visual signal that more content is
/// on the way. When [toolCalls] is non-empty, chips representing each
/// in-flight (or completed) tool call are displayed above the content.
class StreamingBubble extends StatelessWidget {
  const StreamingBubble({
    required this.text,
    this.toolCalls = const [],
    super.key,
  });

  /// The text accumulated so far from `ChatState.liveText`.
  final String text;

  /// Tool call names accumulated so far from `ChatState.liveToolCalls`.
  /// Empty until the model begins invoking tools.
  final List<String> toolCalls;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final colorScheme = Theme.of(context).colorScheme;
    final hasText = text.isNotEmpty;
    final hasToolCalls = toolCalls.isNotEmpty;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(maxWidth: size.width * .75),
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: switch ((hasToolCalls, hasText)) {
          // Tools running, no text yet — spinning chips + typing dots.
          (true, false) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ToolChips.pending(toolCalls: toolCalls),
              const SizedBox(height: 8),
              TypingIndicator(color: colorScheme.onSecondaryContainer),
            ],
          ),

          // Tools done, text streaming — completed chips above markdown.
          (true, true) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ToolChips.done(toolCalls: toolCalls),
              const SizedBox(height: 8),
              MarkdownWithCursor(text: text),
            ],
          ),

          // No tool calls, no text yet — plain typing indicator.
          (false, false) => TypingIndicator(
            color: colorScheme.onSecondaryContainer,
          ),

          // No tool calls, text streaming — plain markdown + cursor.
          (false, true) => MarkdownWithCursor(text: text),
        },
      ),
    );
  }
}

class ToolChips extends StatelessWidget {
  const ToolChips.done({required this.toolCalls, super.key}) : done = true;

  const ToolChips.pending({required this.toolCalls, super.key}) : done = false;

  final bool done;
  final List<String> toolCalls;

  String friendlyToolName(String name) => switch (ToolCall.tryFromName(name)) {
    ToolCall.getCurrentDatetime => 'Getting current date & time',
    ToolCall.addDurationToDatetime => 'Calculating date & time',
    ToolCall.setReminder => 'Setting a reminder',
    _ => name.replaceAll('_', ' '),
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        ...toolCalls.map(
          (name) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (done)
                  Icon(
                    Icons.check_circle_outline,
                    size: 12,
                    color: colorScheme.onPrimaryContainer,
                  )
                else
                  SizedBox.square(
                    dimension: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                const SizedBox(width: 5),
                Text(
                  friendlyToolName(name),
                  style: TextStyle(
                    color: colorScheme.onPrimaryContainer,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class MarkdownWithCursor extends StatefulWidget {
  const MarkdownWithCursor({required this.text, super.key});

  final String text;

  @override
  State<MarkdownWithCursor> createState() => _MarkdownWithCursorState();
}

class _MarkdownWithCursorState extends State<MarkdownWithCursor>
    with SingleTickerProviderStateMixin {
  late final Animation<double> cursorOpacity;
  late final AnimationController cursorController;

  @override
  void initState() {
    super.initState();
    cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 530),
    );

    unawaited(cursorController.repeat(reverse: true));

    cursorOpacity = Tween<double>(begin: 0, end: 1).animate(cursorController);
  }

  @override
  void dispose() {
    cursorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: MarkdownBody(
            data: widget.text,
            styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                .copyWith(
                  p: TextStyle(
                    color: colorScheme.onSecondaryContainer,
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
                    backgroundColor: colorScheme.secondaryContainer.withValues(
                      alpha: 0.5,
                    ),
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
                ),
          ),
        ),
        const SizedBox(width: 2),
        FadeTransition(
          opacity: cursorOpacity,
          child: Container(
            width: 2,
            height: 14,
            margin: const EdgeInsets.only(bottom: 2),
            decoration: BoxDecoration(
              color: colorScheme.onSecondaryContainer,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ),
      ],
    );
  }
}

/// Three bouncing dots shown when streaming has started but no text has
/// arrived yet (e.g. the model is still processing tool calls).
class TypingIndicator extends StatefulWidget {
  @visibleForTesting
  const TypingIndicator({required this.color, super.key});

  final Color color;

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with TickerProviderStateMixin {
  final List<Animation<double>> animations = [];
  final List<AnimationController> controllers = [];

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < 3; i++) {
      final controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
      );
      final animation = Tween<double>(begin: 0, end: -5).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );

      animations.add(animation);
      controllers.add(controller);

      unawaited(
        Future.delayed(Duration(milliseconds: i * 150), () {
          if (mounted) unawaited(controller.repeat(reverse: true));
        }),
      );
    }
  }

  @override
  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        3,
        (i) => AnimatedBuilder(
          animation: animations[i],
          builder: (context, _) => Transform.translate(
            offset: Offset(0, animations[i].value),
            child: Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.7),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
