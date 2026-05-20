import 'dart:convert';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:building_with_claude_api_flutter/chat/bloc/chat_bloc.dart';
import 'package:building_with_claude_api_flutter/chat/models/models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Returns a [ChatBloc] whose [AssetLoader] resolves with [fakeImageBytes].
ChatBloc _buildBloc({Uint8List? fakeImageBytes}) {
  return ChatBloc(
    assetLoader: fakeImageBytes != null
        ? (_) async => ByteData.sublistView(fakeImageBytes)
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
        act: (bloc) => bloc.add(const ChatSubmitted(text: '')),
        expect: () => isEmpty,
      );

      blocTest<ChatBloc, ChatState>(
        'emits [submitting, idle] with pendingMessage for plain text',
        build: _buildBloc,
        act: (bloc) => bloc.add(const ChatSubmitted(text: 'Hello')),
        expect: () => [
          isA<ChatState>()
              .having((s) => s.status, 'status', ChatStatus.submitting)
              .having(
                (s) => s.pendingMessage,
                'pendingMessage',
                InputMessage.user('Hello'),
              ),
          isA<ChatState>()
              .having((s) => s.status, 'status', ChatStatus.idle)
              .having(
                (s) => s.pendingMessage,
                'pendingMessage',
                InputMessage.user('Hello'),
              ),
        ],
      );

      blocTest<ChatBloc, ChatState>(
        'successive submissions each emit their own pendingMessage',
        build: _buildBloc,
        act: (bloc) => bloc
          ..add(const ChatSubmitted(text: 'First'))
          ..add(const ChatSubmitted(text: 'Second')),
        skip: 2, // skip First's [submitting, idle]
        expect: () => [
          isA<ChatState>()
              .having((s) => s.status, 'status', ChatStatus.submitting)
              .having(
                (s) => s.pendingMessage,
                'pendingMessage',
                InputMessage.user('Second'),
              ),
          isA<ChatState>()
              .having((s) => s.status, 'status', ChatStatus.idle)
              .having(
                (s) => s.pendingMessage,
                'pendingMessage',
                InputMessage.user('Second'),
              ),
        ],
      );

      group('with image', () {
        // Three bytes that map to a known base64 string for assertions.
        final fakeBytes = Uint8List.fromList([1, 2, 3]);
        final expectedBase64 = base64Encode(fakeBytes);

        blocTest<ChatBloc, ChatState>(
          'loads and encodes image, emits [submitting, idle]',
          build: () => _buildBloc(fakeImageBytes: fakeBytes),
          act: (bloc) => bloc.add(
            const ChatSubmitted(text: '', image: DemoImage.prop1),
          ),
          expect: () => [
            isA<ChatState>()
                .having((s) => s.status, 'status', ChatStatus.submitting)
                .having(
                  (s) => s.pendingMessage,
                  'pendingMessage',
                  isNotNull,
                ),
            isA<ChatState>().having(
              (s) => s.status,
              'status',
              ChatStatus.idle,
            ),
          ],
        );

        blocTest<ChatBloc, ChatState>(
          'includes text block alongside image when text is non-empty',
          build: () => _buildBloc(fakeImageBytes: fakeBytes),
          act: (bloc) => bloc.add(
            const ChatSubmitted(text: 'Describe this', image: DemoImage.prop1),
          ),
          expect: () => [
            isA<ChatState>()
                .having((s) => s.status, 'status', ChatStatus.submitting)
                .having(
                  (s) => s.pendingMessage,
                  'pendingMessage',
                  InputMessage.userBlocks([
                    InputContentBlock.image(
                      ImageSource.base64(
                        mediaType: ImageMediaType.png,
                        data: expectedBase64,
                      ),
                    ),
                    InputContentBlock.text('Describe this'),
                  ]),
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
          build: () => _buildBloc(fakeImageBytes: fakeBytes),
          act: (bloc) => bloc.add(
            const ChatSubmitted(text: '', image: DemoImage.prop1),
          ),
          expect: () => [
            isA<ChatState>()
                .having((s) => s.status, 'status', ChatStatus.submitting)
                .having(
                  (s) => s.pendingMessage,
                  'pendingMessage',
                  InputMessage.userBlocks([
                    InputContentBlock.image(
                      ImageSource.base64(
                        mediaType: ImageMediaType.png,
                        data: expectedBase64,
                      ),
                    ),
                  ]),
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
