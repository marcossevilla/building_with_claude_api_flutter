import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:anthropic_repository/src/tools/add_duration_to_datetime.dart';
import 'package:anthropic_repository/src/tools/get_current_datetime.dart';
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

      test('skips $PingEvent', () async {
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

  group('getCurrentDatetime', () {
    test('returns string matching default format yyyy-MM-dd HH:mm:ss', () {
      final result = getCurrentDatetime();
      expect(
        RegExp(r'^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$').hasMatch(result),
        isTrue,
      );
    });

    test('formats using a custom dateFormat pattern', () {
      final result = getCurrentDatetime(
        const GetCurrentDatetimeInput(dateFormat: 'yyyy/MM/dd'),
      );
      expect(
        RegExp(r'^\d{4}/\d{2}/\d{2}$').hasMatch(result),
        isTrue,
      );
    });
  });

  group('addDurationToDatetime', () {
    test('adds days to a known datetime', () {
      final result = addDurationToDatetime(
        const AddDurationToDatetimeInput(
          datetime: '2024-01-10T00:00:00',
          days: 5,
        ),
      );
      expect(result, equals('2024-01-15 00:00:00'));
    });

    test('subtracts hours when hours is negative', () {
      final result = addDurationToDatetime(
        const AddDurationToDatetimeInput(
          datetime: '2024-06-01T12:00:00',
          hours: -3,
        ),
      );
      expect(result, equals('2024-06-01 09:00:00'));
    });

    test('adds days, hours, minutes, and seconds together', () {
      final result = addDurationToDatetime(
        const AddDurationToDatetimeInput(
          datetime: '2024-03-01T00:00:00',
          days: 1,
          hours: 2,
          minutes: 3,
          seconds: 4,
        ),
      );
      expect(result, equals('2024-03-02 02:03:04'));
    });

    test('defaults to current datetime when datetime is null', () {
      final before = DateTime.now();
      final result = addDurationToDatetime(
        const AddDurationToDatetimeInput(days: 1),
      );
      final after = DateTime.now();

      final parsed = DateTime.parse(result.replaceFirst(' ', 'T'));
      expect(
        parsed.isAfter(
          before.add(const Duration(days: 1) - const Duration(seconds: 1)),
        ),
        isTrue,
      );
      expect(
        parsed.isBefore(
          after.add(const Duration(days: 1) + const Duration(seconds: 1)),
        ),
        isTrue,
      );
    });
  });
}
