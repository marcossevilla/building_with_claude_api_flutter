import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

class MarkdownTheme extends ThemeExtension<MarkdownTheme> {
  const MarkdownTheme({required this.styleSheet});

  factory MarkdownTheme.fromTheme(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    // MarkdownStyleSheet.fromTheme asserts bodyMedium.fontSize != null.
    //
    // Material 3 ThemeData built outside the widget tree may have null font
    // sizes because geometry is not yet merged. Supply 14.0 as fallback.
    final bodyMedium = theme.textTheme.bodyMedium;
    final safeTheme = theme.copyWith(
      textTheme: theme.textTheme.copyWith(
        bodyMedium: (bodyMedium ?? const TextStyle()).copyWith(
          fontSize: bodyMedium?.fontSize ?? 14.0,
        ),
      ),
    );

    return MarkdownTheme(
      styleSheet: MarkdownStyleSheet.fromTheme(safeTheme).copyWith(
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
          backgroundColor: colorScheme.secondaryContainer.withValues(
            alpha: 0.5,
          ),
          fontFamily: 'monospace',
          fontSize: 13,
        ),
        codeblockDecoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        blockquoteDecoration: BoxDecoration(
          color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
          border: Border(
            left: BorderSide(color: colorScheme.primary, width: 4),
          ),
        ),
      ),
    );
  }

  final MarkdownStyleSheet styleSheet;

  @override
  MarkdownTheme copyWith({MarkdownStyleSheet? styleSheet}) {
    return MarkdownTheme(styleSheet: styleSheet ?? this.styleSheet);
  }

  // MarkdownStyleSheet has no lerp method, theme animations snap.
  @override
  MarkdownTheme lerp(covariant MarkdownTheme? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}
