# feat: add MarkdownTheme ThemeExtension

## Overview

Extract the duplicated `MarkdownStyleSheet` construction from two widgets into a `ThemeExtension<MarkdownTheme>` attached to a new `AppTheme`. Both `MessageBubble` and `MarkdownWithCursor` currently call `MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(...)` inline with nearly identical properties. Centralizing this into the theme removes the duplication and makes the markdown styling a first-class part of the app's design system.

## Current state

Two widgets construct `MarkdownStyleSheet` inline:

| File | Properties set |
|------|---------------|
| `lib/chat/widgets/message_bubble.dart:64` | p, h1, h2, h3, strong, em, code, codeblockDecoration, blockquoteDecoration |
| `lib/chat/live/widgets/streaming_bubble.dart:191` | p, strong, em, code, codeblockDecoration |

Both derive all colors from `Theme.of(context).colorScheme` (no hardcoded values).

`app.dart` constructs `ThemeData` inline with no custom extensions.

## Target architecture

```
lib/app/
  app.dart              (barrel — export new theme files)
  theme/
    app_theme.dart      (AppTheme class)
    markdown_theme.dart (MarkdownTheme ThemeExtension)
  view/
    app.dart            (updated to use AppTheme.light)
```

## Tasks

- [ ] **Create `lib/app/theme/markdown_theme.dart`**
  - Define `MarkdownTheme extends ThemeExtension<MarkdownTheme>`
  - Single field: `final MarkdownStyleSheet styleSheet`
  - Named constructor `MarkdownTheme.fromTheme(ThemeData theme)` — calls `MarkdownStyleSheet.fromTheme(theme).copyWith(...)` with the full union of properties from both widgets (see below)
  - Implement `copyWith` returning a new `MarkdownTheme` with overridden `styleSheet`
  - Implement `lerp` — since `MarkdownStyleSheet` has no native lerp, use `t < 0.5 ? this : other`

- [ ] **Create `lib/app/theme/app_theme.dart`**
  - Define `AppTheme` as an abstract final class (no instances)
  - `static ThemeData get light`:
    1. Construct base `ThemeData` with `useMaterial3: true`, `colorScheme`, and `appBarTheme`
    2. Return `theme.copyWith(extensions: [MarkdownTheme.fromTheme(theme)])`

- [ ] **Update `lib/app/app.dart`**
  - Export `theme/app_theme.dart` and `theme/markdown_theme.dart`

- [ ] **Update `lib/app/view/app.dart`**
  - Replace inline `ThemeData(...)` with `AppTheme.light`
  - Remove the now-unused `Theme.of(context)` call in `build` (the `appBarTheme` background color must move into `AppTheme.light`)

- [ ] **Update `lib/chat/widgets/message_bubble.dart`**
  - Replace `MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(...)` with `Theme.of(context).extension<MarkdownTheme>()!.styleSheet`
  - Remove the `colorScheme` local variable if it becomes unused after this change (it's still used for bubble colors, so keep it)

- [ ] **Update `lib/chat/live/widgets/streaming_bubble.dart`**
  - Same replacement as above in `MarkdownWithCursor.build`

- [ ] **Write tests**
  - `test/app/theme/markdown_theme_test.dart`
    - `MarkdownTheme.fromTheme` produces a `MarkdownStyleSheet` with expected properties
    - `copyWith` overrides the styleSheet
    - `lerp` returns `this` when `t < 0.5`, `other` otherwise
  - Update `test/app/view/app_test.dart` (if it exists) to verify `AppTheme.light` contains a `MarkdownTheme` extension

## `MarkdownStyleSheet` properties to consolidate

The `MarkdownTheme.fromTheme` constructor should set the union of all properties currently spread across both widgets:

```dart
MarkdownTheme.fromTheme(ThemeData theme) {
  final cs = theme.colorScheme;
  return MarkdownTheme(
    styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
      p: TextStyle(color: cs.onSecondaryContainer),
      h1: TextStyle(color: cs.onSecondaryContainer, fontWeight: FontWeight.bold),
      h2: TextStyle(color: cs.onSecondaryContainer, fontWeight: FontWeight.bold),
      h3: TextStyle(color: cs.onSecondaryContainer, fontWeight: FontWeight.bold),
      strong: TextStyle(color: cs.onSecondaryContainer, fontWeight: FontWeight.bold),
      em: TextStyle(color: cs.onSecondaryContainer, fontStyle: FontStyle.italic),
      code: TextStyle(
        color: cs.onSecondaryContainer,
        backgroundColor: cs.secondaryContainer.withValues(alpha: 0.5),
        fontFamily: 'monospace',
        fontSize: 13,
      ),
      codeblockDecoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cs.outlineVariant),
      ),
      blockquoteDecoration: BoxDecoration(
        color: cs.secondaryContainer.withValues(alpha: 0.5),
        border: Border(left: BorderSide(color: cs.primary, width: 4)),
      ),
    ),
  );
}
```

## Design notes

**`AppTheme` construction order.** `ThemeData` must be built before the extension can reference its `colorScheme`, so `AppTheme.light` uses a two-step pattern: build the base theme, then `.copyWith` to attach the extension.

**Null-safe access in consumers.** Using `!` is intentional — both widgets are always rendered inside `MaterialApp` with `AppTheme.light`, so the extension is guaranteed present. In widget tests, pass a `theme` with the extension or use `MarkdownStyleSheet.fromTheme(Theme.of(context))` as a fallback if isolated rendering becomes necessary.

**`lerp`.** `MarkdownStyleSheet` does not expose a `lerp` method, so theme animations between two `MarkdownTheme` values will snap rather than interpolate. This is acceptable for the current use case; document it with a comment in the `lerp` implementation.

**Dark theme.** `AppTheme.dark` is out of scope for this change. Because `MarkdownTheme.fromTheme` accepts any `ThemeData`, adding dark support later is a one-liner.

## Acceptance criteria

- [ ] `dart analyze` passes with no issues
- [ ] `dart run bloc_tools:bloc lint .` passes
- [ ] `very_good test --coverage` passes with no regressions
- [ ] Both `MessageBubble` and `MarkdownWithCursor` contain no inline `MarkdownStyleSheet` construction
- [ ] `Theme.of(context).extension<MarkdownTheme>()` returns a non-null value at runtime
- [ ] `AppTheme.light` is the sole `ThemeData` definition in the app
