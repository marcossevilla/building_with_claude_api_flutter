import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAnthropicRepository extends Mock implements AnthropicRepository {}

void main() {
  group(App, () {
    late AnthropicRepository anthropicRepository;

    setUp(() {
      anthropicRepository = _MockAnthropicRepository();
    });

    testWidgets('renders a $Scaffold', (tester) async {
      await tester.pumpWidget(
        App(
          anthropicRepository: anthropicRepository,
        ),
      );
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });
}
