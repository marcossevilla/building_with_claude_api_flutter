import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/app/app.dart';
import 'package:building_with_claude_api_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAnthropicRepository extends Mock implements AnthropicRepository {}

extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    AnthropicRepository? anthropicRepository,
  }) {
    return pumpWidget(
      RepositoryProvider.value(
        value: anthropicRepository ?? _MockAnthropicRepository(),
        child: MaterialApp(
          theme: AppTheme.light,
          home: widget,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
  }
}
