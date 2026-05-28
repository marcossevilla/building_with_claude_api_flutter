import 'dart:typed_data';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:building_with_claude_api_flutter/chat/normal/bloc/normal_chat_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAnthropicRepository extends Mock implements AnthropicRepository {}

void main() {
  group(NormalChatBloc, () {
    late AnthropicRepository anthropicRepository;

    final messages = [InputMessage.user('Hello')];
    final assistantMessage = InputMessage.assistant('Hi back!');

    setUp(() {
      anthropicRepository = _MockAnthropicRepository();
    });

    NormalChatBloc buildBloc() =>
        NormalChatBloc(anthropicRepository: anthropicRepository);

    group(NormalChatSubmitted, () {
      blocTest<NormalChatBloc, NormalChatState>(
        'emits [loading, idle] with assistantMessage on success',
        setUp: () {
          when(
            () => anthropicRepository.chat(
              messages: any(named: 'messages'),
              extraTools: any(named: 'extraTools'),
              maxTokens: any(named: 'maxTokens'),
            ),
          ).thenAnswer(
            (_) async => ChatResult(
              messages: [...messages, assistantMessage],
              citations: const [],
            ),
          );
        },
        build: buildBloc,
        act: (bloc) => bloc.add(NormalChatSubmitted(messages: messages)),
        expect: () => [
          isA<NormalChatState>().having(
            (s) => s.status,
            'status',
            NormalChatStatus.loading,
          ),
          isA<NormalChatState>()
              .having((s) => s.status, 'status', NormalChatStatus.idle)
              .having(
                (s) => s.assistantMessages,
                'assistantMessages',
                [assistantMessage],
              ),
        ],
      );

      blocTest<NormalChatBloc, NormalChatState>(
        'emits [loading, failure] when chat throws',
        setUp: () {
          when(
            () => anthropicRepository.chat(
              messages: any(named: 'messages'),
              extraTools: any(named: 'extraTools'),
              maxTokens: any(named: 'maxTokens'),
            ),
          ).thenThrow(Exception('API error'));
        },
        build: buildBloc,
        act: (bloc) => bloc.add(NormalChatSubmitted(messages: messages)),
        expect: () => [
          isA<NormalChatState>().having(
            (s) => s.status,
            'status',
            NormalChatStatus.loading,
          ),
          isA<NormalChatState>().having(
            (s) => s.status,
            'status',
            NormalChatStatus.failure,
          ),
        ],
      );

      blocTest<NormalChatBloc, NormalChatState>(
        'downloads file images and includes them in idle state',
        setUp: () {
          when(
            () => anthropicRepository.chat(
              messages: any(named: 'messages'),
              extraTools: any(named: 'extraTools'),
              maxTokens: any(named: 'maxTokens'),
            ),
          ).thenAnswer(
            (_) async => ChatResult(
              messages: [...messages, assistantMessage],
              citations: const [],
              fileOutputIds: const ['file-123'],
            ),
          );
          when(
            () => anthropicRepository.downloadFile(any()),
          ).thenAnswer((_) async => Uint8List.fromList([1, 2, 3]));
        },
        build: buildBloc,
        act: (bloc) => bloc.add(NormalChatSubmitted(messages: messages)),
        expect: () => [
          isA<NormalChatState>().having(
            (s) => s.status,
            'status',
            NormalChatStatus.loading,
          ),
          isA<NormalChatState>()
              .having((s) => s.status, 'status', NormalChatStatus.idle)
              .having(
                (s) => s.fileImages,
                'fileImages',
                isNotEmpty,
              ),
        ],
      );
    });
  });
}
