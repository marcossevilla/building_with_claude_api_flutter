import 'dart:async';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/app/app.dart';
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
    final colorScheme = context.colorScheme;
    final hasText = text.isNotEmpty;
    final hasToolCalls = toolCalls.isNotEmpty;

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: size.width * .75),
        child: Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
        ),
      ),
    );
  }
}

class ToolChips extends StatelessWidget {
  const ToolChips.done({required this.toolCalls, super.key}) : done = true;

  const ToolChips.pending({required this.toolCalls, super.key}) : done = false;

  final bool done;
  final List<String> toolCalls;

  @visibleForTesting
  String friendlyName(String name) {
    final toolCall = ToolCall.tryFromName(name);
    return toolCall?.friendlyName ?? name.replaceAll('_', ' ');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        ...toolCalls.map(
          (name) => Chip(
            avatar: done
                ? Icon(
                    Icons.check_circle_outline,
                    size: 12,
                    color: colorScheme.onPrimaryContainer,
                  )
                : SizedBox.square(
                    dimension: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
            label: Text(friendlyName(name)),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: MarkdownBody(
            data: widget.text,
            styleSheet: context.theme.markdownStyleSheet,
          ),
        ),
        const SizedBox(width: 2),
        FadeTransition(
          opacity: cursorOpacity,
          child: Container(
            width: 2,
            height: 14,
            margin: const EdgeInsets.only(bottom: 2),
            color: context.colorScheme.onSecondaryContainer,
          ),
        ),
      ],
    );
  }
}

class TypingIndicator extends StatefulWidget {
  @visibleForTesting
  const TypingIndicator({required this.color, super.key});

  final Color color;

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  late final List<Animation<double>> animations;

  static const cycleDuration = 700;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: cycleDuration),
    );
    unawaited(controller.repeat());

    animations = List.generate(3, (i) {
      final delayMs = i * 150.0;
      final holdAfterMs = cycleDuration - delayMs - 400;
      return TweenSequence<double>([
        if (delayMs > 0)
          TweenSequenceItem(tween: ConstantTween(0), weight: delayMs),
        TweenSequenceItem(
          tween: Tween<double>(
            begin: 0,
            end: -5,
          ).chain(CurveTween(curve: Curves.easeIn)),
          weight: 200,
        ),
        TweenSequenceItem(
          tween: Tween<double>(
            begin: -5,
            end: 0,
          ).chain(CurveTween(curve: Curves.easeOut)),
          weight: 200,
        ),
        if (holdAfterMs > 0)
          TweenSequenceItem(tween: ConstantTween(0), weight: holdAfterMs),
      ]).animate(controller);
    });
  }

  @override
  void dispose() {
    controller.dispose();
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
