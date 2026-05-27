import 'dart:convert';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:building_with_claude_api_flutter/chat/bloc/chat_bloc.dart';
import 'package:building_with_claude_api_flutter/chat/models/models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAnthropicRepository extends Mock implements AnthropicRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uint8List(0));
  });

  group(ChatBloc, () {
    late AnthropicRepository anthropicRepository;

    setUp(() {
      anthropicRepository = _MockAnthropicRepository();
    });

    ChatBloc buildBloc({Uint8List? fakeBytes}) {
      return ChatBloc(
        anthropicRepository: anthropicRepository,
        assetLoader: fakeBytes != null
            ? (_) async => ByteData.sublistView(fakeBytes)
            : (_) async => ByteData(0),
      );
    }

    group(ChatSubmitted, () {
      blocTest<ChatBloc, ChatState>(
        'emits nothing when text is empty and image is null',
        build: buildBloc,
        act: (bloc) => bloc.add(const TextSubmitted(text: '')),
        expect: () => isEmpty,
      );

      blocTest<ChatBloc, ChatState>(
        'emits [submitting, idle] appending user message to messages',
        build: buildBloc,
        act: (bloc) => bloc.add(const TextSubmitted(text: 'Hello')),
        expect: () => [
          isA<ChatState>()
              .having((s) => s.status, 'status', ChatStatus.submitting)
              .having(
                (s) => s.messages,
                'messages',
                [InputMessage.user('Hello')],
              ),
          isA<ChatState>()
              .having((s) => s.status, 'status', ChatStatus.idle)
              .having(
                (s) => s.messages,
                'messages',
                [InputMessage.user('Hello')],
              ),
        ],
      );

      blocTest<ChatBloc, ChatState>(
        'successive submissions accumulate messages',
        build: buildBloc,
        act: (bloc) => bloc
          ..add(const TextSubmitted(text: 'First'))
          ..add(const TextSubmitted(text: 'Second')),
        skip: 2, // skip First's [submitting, idle]
        expect: () => [
          isA<ChatState>()
              .having((s) => s.status, 'status', ChatStatus.submitting)
              .having(
                (s) => s.messages,
                'messages',
                [InputMessage.user('First'), InputMessage.user('Second')],
              ),
          isA<ChatState>()
              .having((s) => s.status, 'status', ChatStatus.idle)
              .having(
                (s) => s.messages,
                'messages',
                [InputMessage.user('First'), InputMessage.user('Second')],
              ),
        ],
      );

      group('with image', () {
        final fakeBytes = Uint8List.fromList([1, 2, 3]);
        final expectedBase64 = base64Encode(fakeBytes);

        blocTest<ChatBloc, ChatState>(
          'loads and encodes image, emits [submitting, idle]',
          build: () => buildBloc(fakeBytes: fakeBytes),
          act: (bloc) => bloc.add(
            const ImageSubmitted(image: DemoImage.prop1),
          ),
          expect: () => [
            isA<ChatState>()
                .having((s) => s.status, 'status', ChatStatus.submitting)
                .having((s) => s.messages, 'messages', isNotEmpty),
            isA<ChatState>().having(
              (s) => s.status,
              'status',
              ChatStatus.idle,
            ),
          ],
        );

        blocTest<ChatBloc, ChatState>(
          'includes text block alongside image when text is non-empty',
          build: () => buildBloc(fakeBytes: fakeBytes),
          act: (bloc) => bloc.add(
            const ImageSubmitted(image: DemoImage.prop1, text: 'Describe this'),
          ),
          expect: () => [
            isA<ChatState>()
                .having((s) => s.status, 'status', ChatStatus.submitting)
                .having(
                  (s) => s.messages,
                  'messages',
                  [
                    InputMessage.userBlocks([
                      InputContentBlock.image(
                        ImageSource.base64(
                          mediaType: ImageMediaType.png,
                          data: expectedBase64,
                        ),
                      ),
                      InputContentBlock.text('Describe this'),
                    ]),
                  ],
                ),
            isA<ChatState>().having(
              (s) => s.status,
              'status',
              ChatStatus.idle,
            ),
          ],
        );

        blocTest<ChatBloc, ChatState>(
          'omits text block when text is empty alongside image',
          build: () => buildBloc(fakeBytes: fakeBytes),
          act: (bloc) => bloc.add(
            const ImageSubmitted(image: DemoImage.prop1),
          ),
          expect: () => [
            isA<ChatState>()
                .having((s) => s.status, 'status', ChatStatus.submitting)
                .having(
                  (s) => s.messages,
                  'messages',
                  [
                    InputMessage.userBlocks([
                      InputContentBlock.image(
                        ImageSource.base64(
                          mediaType: ImageMediaType.png,
                          data: expectedBase64,
                        ),
                      ),
                    ]),
                  ],
                ),
            isA<ChatState>().having(
              (s) => s.status,
              'status',
              ChatStatus.idle,
            ),
          ],
        );
      });

      group('with document (pdf)', () {
        final fakeBytes = Uint8List.fromList([1, 2, 3]);
        final expectedBase64 = base64Encode(fakeBytes);

        blocTest<ChatBloc, ChatState>(
          'loads and encodes pdf, emits [submitting, idle]',
          build: () => buildBloc(fakeBytes: fakeBytes),
          act: (bloc) => bloc.add(
            const DocumentSubmitted(document: DemoDocument.earth),
          ),
          expect: () => [
            isA<ChatState>()
                .having((s) => s.status, 'status', ChatStatus.submitting)
                .having((s) => s.messages, 'messages', isNotEmpty),
            isA<ChatState>().having(
              (s) => s.status,
              'status',
              ChatStatus.idle,
            ),
          ],
        );

        blocTest<ChatBloc, ChatState>(
          'includes text block alongside pdf when text is non-empty',
          build: () => buildBloc(fakeBytes: fakeBytes),
          act: (bloc) => bloc.add(
            const DocumentSubmitted(
              document: DemoDocument.earth,
              text: 'Summarize this',
            ),
          ),
          expect: () => [
            isA<ChatState>()
                .having((s) => s.status, 'status', ChatStatus.submitting)
                .having(
                  (s) => s.messages,
                  'messages',
                  [
                    InputMessage.userBlocks([
                      InputContentBlock.document(
                        DocumentSource.base64Pdf(expectedBase64),
                        title: DemoDocument.earth.displayName,
                        citations: const RequestCitationsConfig(),
                      ),
                      InputContentBlock.text('Summarize this'),
                    ]),
                  ],
                ),
            isA<ChatState>().having(
              (s) => s.status,
              'status',
              ChatStatus.idle,
            ),
          ],
        );

        blocTest<ChatBloc, ChatState>(
          'omits text block when text is empty alongside pdf',
          build: () => buildBloc(fakeBytes: fakeBytes),
          act: (bloc) => bloc.add(
            const DocumentSubmitted(document: DemoDocument.earth),
          ),
          expect: () => [
            isA<ChatState>()
                .having((s) => s.status, 'status', ChatStatus.submitting)
                .having(
                  (s) => s.messages,
                  'messages',
                  [
                    InputMessage.userBlocks([
                      InputContentBlock.document(
                        DocumentSource.base64Pdf(expectedBase64),
                        title: DemoDocument.earth.displayName,
                        citations: const RequestCitationsConfig(),
                      ),
                    ]),
                  ],
                ),
            isA<ChatState>().having(
              (s) => s.status,
              'status',
              ChatStatus.idle,
            ),
          ],
        );
      });

      group('with document (upload)', () {
        final fakeBytes = Uint8List.fromList([1, 2, 3]);

        setUp(() {
          when(
            () => anthropicRepository.uploadFile(
              bytes: any(named: 'bytes'),
              fileName: any(named: 'fileName'),
            ),
          ).thenAnswer(
            (_) async => FileMetadata(
              id: 'fake-file-id',
              filename: 'streaming.csv',
              mimeType: 'text/csv',
              sizeBytes: 3,
              createdAt: DateTime(2025),
            ),
          );
        });

        blocTest<ChatBloc, ChatState>(
          'uploads file and builds containerUpload message, '
          'emits [submitting, idle]',
          build: () => buildBloc(fakeBytes: fakeBytes),
          act: (bloc) => bloc.add(
            const DocumentSubmitted(document: DemoDocument.streaming),
          ),
          expect: () => [
            isA<ChatState>()
                .having((s) => s.status, 'status', ChatStatus.submitting)
                .having(
                  (s) => s.messages,
                  'messages',
                  [
                    InputMessage.userBlocks([
                      InputContentBlock.containerUpload(fileId: 'fake-file-id'),
                    ]),
                  ],
                ),
            isA<ChatState>().having((s) => s.status, 'status', ChatStatus.idle),
          ],
        );

        blocTest<ChatBloc, ChatState>(
          'includes text block before containerUpload when text is non-empty',
          build: () => buildBloc(fakeBytes: fakeBytes),
          act: (bloc) => bloc.add(
            const DocumentSubmitted(
              document: DemoDocument.streaming,
              text: 'Analyse churn',
            ),
          ),
          expect: () => [
            isA<ChatState>()
                .having((s) => s.status, 'status', ChatStatus.submitting)
                .having(
                  (s) => s.messages,
                  'messages',
                  [
                    InputMessage.userBlocks([
                      InputContentBlock.text('Analyse churn'),
                      InputContentBlock.containerUpload(fileId: 'fake-file-id'),
                    ]),
                  ],
                ),
            isA<ChatState>().having(
              (s) => s.status,
              'status',
              ChatStatus.idle,
            ),
          ],
        );
      });
    });

    group(ChatMessageReceived, () {
      final assistantMessage = InputMessage.assistant('Hello back!');

      blocTest<ChatBloc, ChatState>(
        'appends assistant message to messages',
        build: buildBloc,
        seed: () => ChatState(messages: [InputMessage.user('Hello')]),
        act: (bloc) => bloc.add(
          ChatMessageReceived(message: assistantMessage),
        ),
        expect: () => [
          isA<ChatState>().having(
            (s) => s.messages,
            'messages',
            [InputMessage.user('Hello'), assistantMessage],
          ),
        ],
      );

      blocTest<ChatBloc, ChatState>(
        'appends to initially empty messages list',
        build: buildBloc,
        act: (bloc) => bloc.add(
          ChatMessageReceived(message: assistantMessage),
        ),
        expect: () => [
          isA<ChatState>().having(
            (s) => s.messages,
            'messages',
            [assistantMessage],
          ),
        ],
      );

      blocTest<ChatBloc, ChatState>(
        'appends multiple messages in sequence',
        build: buildBloc,
        act: (bloc) => bloc
          ..add(ChatMessageReceived(message: assistantMessage))
          ..add(
            ChatMessageReceived(
              message: InputMessage.assistant('Second reply'),
            ),
          ),
        expect: () => [
          isA<ChatState>().having(
            (s) => s.messages,
            'messages',
            [assistantMessage],
          ),
          isA<ChatState>().having(
            (s) => s.messages,
            'messages',
            [assistantMessage, InputMessage.assistant('Second reply')],
          ),
        ],
      );
    });

    group(ChatModeToggled, () {
      blocTest<ChatBloc, ChatState>(
        'toggles useLive from false to true',
        build: buildBloc,
        act: (bloc) => bloc.add(const ChatModeToggled()),
        expect: () => [
          isA<ChatState>().having((s) => s.useLive, 'useLive', isTrue),
        ],
      );

      blocTest<ChatBloc, ChatState>(
        'toggles useLive back to false on second toggle',
        build: buildBloc,
        act: (bloc) => bloc
          ..add(const ChatModeToggled())
          ..add(const ChatModeToggled()),
        skip: 1,
        expect: () => [
          isA<ChatState>().having((s) => s.useLive, 'useLive', isFalse),
        ],
      );
    });
  });
}
