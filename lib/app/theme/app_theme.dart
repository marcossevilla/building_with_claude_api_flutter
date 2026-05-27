import 'package:building_with_claude_api_flutter/app/theme/markdown_theme.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
    );

    final theme = ThemeData(
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.inversePrimary,
      ),
      useMaterial3: true,
    );

    return theme.copyWith(
      extensions: [MarkdownTheme.fromTheme(theme)],
    );
  }
}
