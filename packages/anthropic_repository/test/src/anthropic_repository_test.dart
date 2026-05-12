import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _MockAnthropicClient extends Mock implements AnthropicClient {}

void main() {
  group(AnthropicRepository, () {
    late AnthropicClient client;

    setUp(() {
      client = _MockAnthropicClient();
    });

    test('can be instantiated', () {
      expect(
        AnthropicRepository(
          client: client,
          systemPrompt: "You're a Python engineer who writes very concise code",
        ),
        isNotNull,
      );
    });
  });
}
