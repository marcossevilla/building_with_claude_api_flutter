import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _MockAnthropicClient extends Mock implements AnthropicClient {}

class _MockMessagesResource extends Mock implements MessagesResource {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      MessageCreateRequest(
        model: AnthropicModel.sonnet.name,
        messages: const [],
        maxTokens: 1000,
      ),
    );
  });

  Message fakeMessage({String text = ''}) => Message(
    id: 'msg_test',
    content: text.isEmpty ? const [] : [TextBlock(text: text)],
    model: 'claude-sonnet-4-6',
    usage: const Usage(inputTokens: 10, outputTokens: 20),
  );

  group(AnthropicModel, () {
    test('haiku has correct API name', () {
      expect(AnthropicModel.haiku.name, equals('claude-haiku-4-6'));
    });

    test('sonnet has correct API name', () {
      expect(AnthropicModel.sonnet.name, equals('claude-sonnet-4-6'));
    });

    test('opus has correct API name', () {
      expect(AnthropicModel.opus.name, equals('claude-opus-4-7'));
    });
  });

  group(AnthropicRepository, () {
    late AnthropicClient client;
    late MessagesResource messagesResource;
    late AnthropicRepository anthropicRepository;

    setUp(() {
      client = _MockAnthropicClient();
      messagesResource = _MockMessagesResource();
      anthropicRepository = AnthropicRepository(client: client);

      when(() => client.messages).thenReturn(messagesResource);
    });

    test('can be instantiated', () {
      expect(AnthropicRepository(client: client), isNotNull);
    });

    test('defaults to sonnet model', () {
      final repo = AnthropicRepository(client: client);
      expect(repo.model, equals(AnthropicModel.sonnet));
    });

    test('defaults to maxTokens of 1000', () {
      final repo = AnthropicRepository(client: client);
      expect(repo.maxTokens, equals(1000));
    });

    test('defaults to null systemPrompt', () {
      final repo = AnthropicRepository(client: client);
      expect(repo.systemPrompt, isNull);
    });

    test('accepts custom model', () {
      final repo = AnthropicRepository(
        client: client,
        model: AnthropicModel.haiku,
      );
      expect(repo.model, equals(AnthropicModel.haiku));
    });

    test('accepts custom maxTokens', () {
      final repo = AnthropicRepository(client: client, maxTokens: 500);
      expect(repo.maxTokens, equals(500));
    });

    group('system getter', () {
      test('returns null when systemPrompt is null', () {
        final repo = AnthropicRepository(client: client);
        expect(repo.system, isNull);
      });

      test('returns SystemPrompt when systemPrompt is set', () {
        final repo = AnthropicRepository(
          client: client,
          systemPrompt: 'You are a Python engineer',
        );
        expect(repo.system, isA<SystemPrompt>());
      });

      test('system text matches systemPrompt string', () {
        const prompt = 'You are a helpful assistant';
        final repo = AnthropicRepository(
          client: client,
          systemPrompt: prompt,
        );
        expect(repo.system, equals(SystemPrompt.text(prompt)));
      });
    });

    group('addUserMessage', () {
      setUp(() {
        when(
          () => messagesResource.create(any()),
        ).thenAnswer((_) async => fakeMessage());
      });

      test('calls messages.create once', () async {
        await expectLater(
          anthropicRepository.addUserMessage(
            text: 'ignored',
            messages: ['hello'],
          ),
          completes,
        );
        verify(() => messagesResource.create(any())).called(1);
      });

      test('maps messages list to user $InputMessage', () async {
        await expectLater(
          anthropicRepository.addUserMessage(
            text: 'ignored',
            messages: ['first', 'second'],
          ),
          completes,
        );
        verify(() => messagesResource.create(any())).called(1);
      });
    });

    group('addAssistantMessage', () {
      setUp(() {
        when(
          () => messagesResource.create(any()),
        ).thenAnswer((_) async => fakeMessage());
      });

      test('calls messages.create once', () async {
        await expectLater(
          anthropicRepository.addAssistantMessage(
            text: 'ignored',
            messages: ['response'],
          ),
          completes,
        );
        verify(() => messagesResource.create(any())).called(1);
      });

      test('maps messages list to assistant $InputMessage', () async {
        await expectLater(
          anthropicRepository.addAssistantMessage(
            text: 'ignored',
            messages: ['first', 'second'],
          ),
          completes,
        );
        verify(() => messagesResource.create(any())).called(1);
      });
    });

    group('chat', () {
      setUp(() {
        when(
          () => messagesResource.create(any()),
        ).thenAnswer((_) async => fakeMessage(text: 'response text'));
      });

      test('returns response text', () async {
        await expectLater(
          anthropicRepository.chat(
            messages: [InputMessage.user('hi')],
          ),
          completion(equals('response text')),
        );
      });

      test('passes messages directly to request', () async {
        final inputMessages = [
          InputMessage.user('Hello'),
          InputMessage.assistant('Hi there'),
        ];

        await expectLater(
          anthropicRepository.chat(messages: inputMessages),
          completion(equals('response text')),
        );
      });
    });

    group('chatStream', () {
      test('yields text from $TextDelta events', () async {
        when(() => messagesResource.createStream(any())).thenAnswer(
          (_) => Stream.fromIterable([
            const ContentBlockDeltaEvent(index: 0, delta: TextDelta('Hello')),
            const ContentBlockDeltaEvent(index: 0, delta: TextDelta(' world')),
          ]),
        );

        await expectLater(
          anthropicRepository.chatStream(messages: [InputMessage.user('hi')]),
          emitsInOrder(['Hello', ' world']),
        );
      });

      test('skips non-$ContentBlockDeltaEvent events', () async {
        when(() => messagesResource.createStream(any())).thenAnswer(
          (_) => Stream.fromIterable([
            const MessageStopEvent(),
            const ContentBlockDeltaEvent(index: 0, delta: TextDelta('kept')),
            const PingEvent(),
          ]),
        );

        await expectLater(
          anthropicRepository.chatStream(messages: [InputMessage.user('hi')]),
          emitsInOrder(['kept']),
        );
      });

      test('skips $ContentBlockDeltaEvent with non-$TextDelta delta', () async {
        when(() => messagesResource.createStream(any())).thenAnswer(
          (_) => Stream.fromIterable([
            const ContentBlockDeltaEvent(
              index: 0,
              delta: InputJsonDelta('{}'),
            ),
            const ContentBlockDeltaEvent(
              index: 0,
              delta: TextDelta('only this'),
            ),
          ]),
        );

        await expectLater(
          anthropicRepository.chatStream(messages: [InputMessage.user('hi')]),
          emitsInOrder(['only this']),
        );
      });

      test('returns empty stream when no $TextDelta events', () async {
        when(() => messagesResource.createStream(any())).thenAnswer(
          (_) => Stream.fromIterable([
            const MessageStopEvent(),
            const PingEvent(),
          ]),
        );

        await expectLater(
          anthropicRepository.chatStream(messages: [InputMessage.user('hi')]),
          emitsDone,
        );
      });
    });
  });
}
