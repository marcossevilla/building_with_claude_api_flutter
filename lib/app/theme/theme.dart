import 'package:building_with_claude_api_flutter/app/theme/markdown_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

export 'app_theme.dart';
export 'markdown_theme.dart';

extension ThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
}

extension MarkdownThemeDataX on ThemeData {
  MarkdownStyleSheet get markdownStyleSheet {
    final styleSheet = extension<MarkdownTheme>()?.styleSheet;
    return styleSheet ?? MarkdownStyleSheet.fromTheme(this);
  }
}
