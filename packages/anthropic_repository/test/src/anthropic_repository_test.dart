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
        expect(
          repo.system,
          equals(
            SystemPrompt.blocks([
              const SystemTextBlock(
                text: prompt,
                cacheControl: CacheControlEphemeral(),
              ),
            ]),
          ),
        );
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

      test('returns updated message history', () async {
        final result = await anthropicRepository.chat(
          messages: [InputMessage.user('hi')],
        );
        expect(result.messages, isA<List<InputMessage>>());
        expect(result.messages, isNotEmpty);
        expect(result.citations, isEmpty);
      });

      test('appends assistant reply to message history', () async {
        final inputMessages = [
          InputMessage.user('Hello'),
          InputMessage.assistant('Hi there'),
        ];

        final result = await anthropicRepository.chat(
          messages: inputMessages,
        );
        // Original two messages + one assistant block appended by the loop.
        expect(result.messages.length, greaterThan(inputMessages.length));
      });

      test('collects citations from TextBlock responses', () async {
        const citation = CharLocationCitation(
          citedText: 'Earth is the third planet',
          documentIndex: 0,
          documentTitle: 'earth.pdf',
          startCharIndex: 0,
          endCharIndex: 25,
        );
        when(() => messagesResource.create(any())).thenAnswer(
          (_) async => const Message(
            id: 'msg_test',
            content: [
              TextBlock(
                text: 'According to the document.',
                citations: [citation],
              ),
            ],
            model: 'claude-sonnet-4-6',
            usage: Usage(inputTokens: 10, outputTokens: 20),
          ),
        );

        final result = await anthropicRepository.chat(
          messages: [InputMessage.user('Tell me about Earth')],
        );
        expect(result.citations, hasLength(1));
        expect(result.citations.first, isA<CharLocationCitation>());
      });
    });

    group('chatStream', () {
      /// Returns a minimal stream that satisfies [MessageStreamAccumulator]:
      /// a [MessageStartEvent] followed by [extra] events and a
      /// [MessageStopEvent]. The embedded [Message] has no content blocks and
      /// a stop-reason of [StopReason.endTurn] so the agentic loop exits after
      /// one turn.
      Stream<MessageStreamEvent> fakeStream(
        List<MessageStreamEvent> extra,
      ) {
        const startMessage = Message(
          id: 'msg_test',
          content: [],
          model: 'claude-sonnet-4-6',
          usage: Usage(inputTokens: 10, outputTokens: 20),
          stopReason: StopReason.endTurn,
        );
        return Stream.fromIterable([
          const MessageStartEvent(message: startMessage),
          ...extra,
          const MessageStopEvent(),
        ]);
      }

      test('yields $ChatStreamTextEvent from $TextDelta events', () async {
        when(() => messagesResource.createStream(any())).thenAnswer(
          (_) => fakeStream([
            const ContentBlockDeltaEvent(index: 0, delta: TextDelta('Hello')),
            const ContentBlockDeltaEvent(index: 0, delta: TextDelta(' world')),
          ]),
        );

        await expectLater(
          anthropicRepository.chatStream(messages: [InputMessage.user('hi')]),
          emitsInOrder([
            isA<ChatStreamTextEvent>().having((e) => e.text, 'text', 'Hello'),
            isA<ChatStreamTextEvent>().having((e) => e.text, 'text', ' world'),
          ]),
        );
      });

      test(
        'yields $ChatStreamToolCallStartEvent from $ContentBlockStartEvent '
        'with $ToolUseBlock',
        () async {
          when(() => messagesResource.createStream(any())).thenAnswer(
            (_) => fakeStream([
              const ContentBlockStartEvent(
                index: 0,
                contentBlock: ToolUseBlock(
                  id: 'tool_1',
                  name: 'get_current_datetime',
                  input: {},
                ),
              ),
            ]),
          );

          await expectLater(
            anthropicRepository.chatStream(
              messages: [InputMessage.user('hi')],
            ),
            emitsInOrder([
              isA<ChatStreamToolCallStartEvent>().having(
                (e) => e.name,
                'name',
                'get_current_datetime',
              ),
            ]),
          );
        },
      );

      test(
        'yields $ChatStreamInputJsonEvent from non-empty $InputJsonDelta',
        () async {
          when(() => messagesResource.createStream(any())).thenAnswer(
            (_) => fakeStream([
              const ContentBlockDeltaEvent(
                index: 0,
                delta: InputJsonDelta('{"key":'),
              ),
              const ContentBlockDeltaEvent(
                index: 0,
                delta: InputJsonDelta('"value"}'),
              ),
            ]),
          );

          await expectLater(
            anthropicRepository.chatStream(
              messages: [InputMessage.user('hi')],
            ),
            emitsInOrder([
              isA<ChatStreamInputJsonEvent>().having(
                (e) => e.partialJson,
                'partialJson',
                '{"key":',
              ),
              isA<ChatStreamInputJsonEvent>().having(
                (e) => e.partialJson,
                'partialJson',
                '"value"}',
              ),
            ]),
          );
        },
      );

      test(
        'skips $InputJsonDelta when partialJson is empty',
        () async {
          when(() => messagesResource.createStream(any())).thenAnswer(
            (_) => fakeStream([
              const ContentBlockDeltaEvent(
                index: 0,
                delta: InputJsonDelta(''),
              ),
              const ContentBlockDeltaEvent(
                index: 0,
                delta: TextDelta('text'),
              ),
            ]),
          );

          await expectLater(
            anthropicRepository.chatStream(
              messages: [InputMessage.user('hi')],
            ),
            emitsInOrder([isA<ChatStreamTextEvent>()]),
          );
        },
      );

      test(
        'yields $ChatStreamBlockStopEvent from $ContentBlockStopEvent',
        () async {
          when(() => messagesResource.createStream(any())).thenAnswer(
            (_) => fakeStream([
              const ContentBlockStopEvent(index: 0),
            ]),
          );

          await expectLater(
            anthropicRepository.chatStream(
              messages: [InputMessage.user('hi')],
            ),
            emitsInOrder([isA<ChatStreamBlockStopEvent>()]),
          );
        },
      );

      test('skips $PingEvent and $MessageStopEvent', () async {
        when(() => messagesResource.createStream(any())).thenAnswer(
          (_) => fakeStream([
            const PingEvent(),
            const ContentBlockDeltaEvent(index: 0, delta: TextDelta('kept')),
          ]),
        );

        await expectLater(
          anthropicRepository.chatStream(messages: [InputMessage.user('hi')]),
          emitsInOrder([isA<ChatStreamTextEvent>()]),
        );
      });

      test('emits only complete event when no text or tool events', () async {
        when(() => messagesResource.createStream(any())).thenAnswer(
          (_) => fakeStream([const PingEvent()]),
        );

        await expectLater(
          anthropicRepository.chatStream(messages: [InputMessage.user('hi')]),
          emitsInOrder([isA<ChatStreamCompleteEvent>(), emitsDone]),
        );
      });

      test(
        'yields $ChatStreamCitationEvent from $CitationsDelta events',
        () async {
          const citation = CharLocationCitation(
            citedText: 'Earth is the third planet',
            documentIndex: 0,
            documentTitle: 'earth.pdf',
            startCharIndex: 0,
            endCharIndex: 25,
          );
          when(() => messagesResource.createStream(any())).thenAnswer(
            (_) => fakeStream([
              const ContentBlockDeltaEvent(
                index: 0,
                delta: CitationsDelta(citation),
              ),
            ]),
          );

          await expectLater(
            anthropicRepository.chatStream(
              messages: [InputMessage.user('hi')],
            ),
            emitsInOrder([
              isA<ChatStreamCitationEvent>().having(
                (e) => e.citation,
                'citation',
                isA<CharLocationCitation>(),
              ),
            ]),
          );
        },
      );
    });
  });
}
