import 'package:building_with_claude_api_flutter/app/theme/markdown_theme.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
    );
    final base = ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.inversePrimary,
      ),
      cardTheme: cardTheme(colorScheme),
      chipTheme: chipTheme(colorScheme),
      textTheme: textTheme(base.textTheme, colorScheme),
      extensions: [
        MarkdownTheme.fromTheme(base),
      ],
    );
  }

  static CardThemeData cardTheme(ColorScheme cs) => CardThemeData(
    color: cs.secondaryContainer,
    margin: EdgeInsets.zero,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  );

  static ChipThemeData chipTheme(ColorScheme cs) => ChipThemeData(
    backgroundColor: cs.primaryContainer,
    labelStyle: TextStyle(
      color: cs.onPrimaryContainer,
      fontSize: 12,
      fontWeight: FontWeight.w500,
    ),
    side: BorderSide.none,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  );

  static TextTheme textTheme(TextTheme base, ColorScheme cs) => base.copyWith(
    bodySmall: base.bodySmall?.copyWith(color: cs.outline),
    labelSmall: base.labelSmall?.copyWith(color: cs.onSurfaceVariant),
    labelMedium: base.labelMedium?.copyWith(color: cs.onSurfaceVariant),
  );
}
