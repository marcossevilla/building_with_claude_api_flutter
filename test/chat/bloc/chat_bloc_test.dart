import 'dart:convert';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:building_with_claude_api_flutter/chat/bloc/chat_bloc.dart';
import 'package:building_with_claude_api_flutter/chat/models/models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Returns a [ChatBloc] whose [AssetLoader] resolves with [fakeBytes].
ChatBloc _buildBloc({Uint8List? fakeBytes}) {
  return ChatBloc(
    assetLoader: fakeBytes != null
        ? (_) async => ByteData.sublistView(fakeBytes)
        : (_) async => ByteData(0),
  );
}

void main() {
  group('ChatBloc', () {
    test('initial state is ChatState()', () {
      expect(_buildBloc().state, const ChatState());
    });

    group('ChatSubmitted', () {
      blocTest<ChatBloc, ChatState>(
        'emits nothing when text is empty and image is null',
        build: _buildBloc,
        act: (bloc) => bloc.add(const TextSubmitted(text: '')),
        expect: () => isEmpty,
      );

      blocTest<ChatBloc, ChatState>(
        'emits [submitting, idle] appending user message to messages',
        build: _buildBloc,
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
        build: _buildBloc,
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
        // Three bytes that map to a known base64 string for assertions.
        final fakeBytes = Uint8List.fromList([1, 2, 3]);
        final expectedBase64 = base64Encode(fakeBytes);

        blocTest<ChatBloc, ChatState>(
          'loads and encodes image, emits [submitting, idle]',
          build: () => _buildBloc(fakeBytes: fakeBytes),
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
          build: () => _buildBloc(fakeBytes: fakeBytes),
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
          build: () => _buildBloc(fakeBytes: fakeBytes),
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

      group('with pdf', () {
        final fakeBytes = Uint8List.fromList([1, 2, 3]);
        final expectedBase64 = base64Encode(fakeBytes);

        blocTest<ChatBloc, ChatState>(
          'loads and encodes pdf, emits [submitting, idle]',
          build: () => _buildBloc(fakeBytes: fakeBytes),
          act: (bloc) => bloc.add(const PdfSubmitted(pdf: DemoPdf.earth)),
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
          build: () => _buildBloc(fakeBytes: fakeBytes),
          act: (bloc) => bloc.add(
            const PdfSubmitted(pdf: DemoPdf.earth, text: 'Summarize this'),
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
                        title: DemoPdf.earth.displayName,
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
          build: () => _buildBloc(fakeBytes: fakeBytes),
          act: (bloc) => bloc.add(const PdfSubmitted(pdf: DemoPdf.earth)),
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
                        title: DemoPdf.earth.displayName,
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
    });

    group('ChatMessageReceived', () {
      final assistantMessage = InputMessage.assistant('Hello back!');

      blocTest<ChatBloc, ChatState>(
        'appends assistant message to messages',
        build: _buildBloc,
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
    });

    group('ChatModeToggled', () {
      blocTest<ChatBloc, ChatState>(
        'toggles useLive from false to true',
        build: _buildBloc,
        act: (bloc) => bloc.add(const ChatModeToggled()),
        expect: () => [
          isA<ChatState>().having((s) => s.useLive, 'useLive', isTrue),
        ],
      );

      blocTest<ChatBloc, ChatState>(
        'toggles useLive back to false on second toggle',
        build: _buildBloc,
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
