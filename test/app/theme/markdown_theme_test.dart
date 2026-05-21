import 'package:building_with_claude_api_flutter/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MarkdownTheme', () {
    late ThemeData theme;

    setUp(() {
      theme = ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      );
    });

    group('fromTheme', () {
      test('creates a non-null MarkdownStyleSheet', () {
        final markdownTheme = MarkdownTheme.fromTheme(theme);
        expect(markdownTheme.styleSheet, isA<MarkdownStyleSheet>());
      });

      test('p color matches onSecondaryContainer', () {
        final markdownTheme = MarkdownTheme.fromTheme(theme);
        expect(
          markdownTheme.styleSheet.p?.color,
          theme.colorScheme.onSecondaryContainer,
        );
      });

      test('h1 color matches onSecondaryContainer', () {
        final markdownTheme = MarkdownTheme.fromTheme(theme);
        expect(
          markdownTheme.styleSheet.h1?.color,
          theme.colorScheme.onSecondaryContainer,
        );
      });

      test('code fontFamily is monospace', () {
        final markdownTheme = MarkdownTheme.fromTheme(theme);
        expect(markdownTheme.styleSheet.code?.fontFamily, 'monospace');
      });

      test('code fontSize is 13', () {
        final markdownTheme = MarkdownTheme.fromTheme(theme);
        expect(markdownTheme.styleSheet.code?.fontSize, 13);
      });
    });

    group('copyWith', () {
      test('returns new instance with overridden styleSheet', () {
        final original = MarkdownTheme.fromTheme(theme);
        final newStyleSheet = MarkdownStyleSheet();
        final copy = original.copyWith(styleSheet: newStyleSheet);
        expect(copy.styleSheet, newStyleSheet);
      });

      test('preserves styleSheet when no argument given', () {
        final original = MarkdownTheme.fromTheme(theme);
        final copy = original.copyWith();
        expect(copy.styleSheet, original.styleSheet);
      });
    });

    group('lerp', () {
      late MarkdownTheme a;
      late MarkdownTheme b;

      setUp(() {
        a = MarkdownTheme.fromTheme(theme);
        b = MarkdownTheme.fromTheme(
          theme.copyWith(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
          ),
        );
      });

      test('returns this when other is null', () {
        expect(a.lerp(null, 0.9), same(a));
      });

      test('returns this when t < 0.5', () {
        expect(a.lerp(b, 0.3), same(a));
      });

      test('returns other when t >= 0.5', () {
        expect(a.lerp(b, 0.5), same(b));
      });

      test('returns other when t > 0.5', () {
        expect(a.lerp(b, 0.8), same(b));
      });
    });
  });

  group('AppTheme', () {
    test('light contains a MarkdownTheme extension', () {
      expect(
        AppTheme.light.extension<MarkdownTheme>(),
        isA<MarkdownTheme>(),
      );
    });

    test('light uses Material 3', () {
      expect(AppTheme.light.useMaterial3, isTrue);
    });
  });
}
