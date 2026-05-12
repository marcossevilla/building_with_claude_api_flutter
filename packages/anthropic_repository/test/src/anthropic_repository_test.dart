import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:anthropic_sdk_dart/anthropic_sdk_dart.dart';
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
      expect(AnthropicRepository(client: client), isNotNull);
    });
  });
}
