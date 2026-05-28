import 'dart:typed_data';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:building_with_claude_api_flutter/chat/live/bloc/live_chat_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAnthropicRepository extends Mock implements AnthropicRepository {}

void main() {
  group(LiveChatBloc, () {
    late AnthropicRepository anthropicRepository;

    final messages = [InputMessage.user('Hello')];
    final assistantMessage = InputMessage.assistant('Hi back!');

    setUp(() {
      anthropicRepository = _MockAnthropicRepository();
    });

    LiveChatBloc buildBloc() => LiveChatBloc(
      anthropicRepository: anthropicRepository,
    );

    Stream<ChatStreamEvent> fakeStream(List<ChatStreamEvent> events) {
      return Stream.fromIterable(events);
    }

    group(LiveChatSubmitted, () {
      blocTest<LiveChatBloc, LiveChatState>(
        'emits [loading, idle] with assistantMessages on success',
        setUp: () {
          when(
            () => anthropicRepository.chatStream(
              messages: any(named: 'messages'),
              extraTools: any(named: 'extraTools'),
              maxTokens: any(named: 'maxTokens'),
            ),
          ).thenAnswer(
            (_) => fakeStream([
              ChatStreamCompleteEvent([assistantMessage]),
            ]),
          );
        },
        build: buildBloc,
        act: (bloc) => bloc.add(LiveChatSubmitted(messages: messages)),
        expect: () => [
          isA<LiveChatState>().having(
            (s) => s.status,
            'status',
            LiveChatStatus.loading,
          ),
          isA<LiveChatState>()
              .having((s) => s.status, 'status', LiveChatStatus.idle)
              .having(
                (s) => s.assistantMessages,
                'assistantMessages',
                [assistantMessage],
              ),
        ],
      );

      blocTest<LiveChatBloc, LiveChatState>(
        'emits [loading, failure] when stream errors',
        setUp: () {
          when(
            () => anthropicRepository.chatStream(
              messages: any(named: 'messages'),
              extraTools: any(named: 'extraTools'),
              maxTokens: any(named: 'maxTokens'),
            ),
          ).thenAnswer(
            (_) => Stream.error(Exception('stream error')),
          );
        },
        build: buildBloc,
        act: (bloc) => bloc.add(LiveChatSubmitted(messages: messages)),
        expect: () => [
          isA<LiveChatState>().having(
            (s) => s.status,
            'status',
            LiveChatStatus.loading,
          ),
          isA<LiveChatState>().having(
            (s) => s.status,
            'status',
            LiveChatStatus.failure,
          ),
        ],
      );

      blocTest<LiveChatBloc, LiveChatState>(
        'accumulates liveText as text events arrive',
        setUp: () {
          when(
            () => anthropicRepository.chatStream(
              messages: any(named: 'messages'),
              extraTools: any(named: 'extraTools'),
              maxTokens: any(named: 'maxTokens'),
            ),
          ).thenAnswer(
            (_) => fakeStream([
              const ChatStreamTextEvent('Hello'),
              const ChatStreamTextEvent(' world'),
              ChatStreamCompleteEvent([assistantMessage]),
            ]),
          );
        },
        build: buildBloc,
        act: (bloc) => bloc.add(LiveChatSubmitted(messages: messages)),
        expect: () => [
          isA<LiveChatState>().having(
            (s) => s.status,
            'status',
            LiveChatStatus.loading,
          ),
          isA<LiveChatState>().having(
            (s) => s.liveText,
            'liveText',
            'Hello',
          ),
          isA<LiveChatState>().having(
            (s) => s.liveText,
            'liveText',
            'Hello world',
          ),
          isA<LiveChatState>()
              .having((s) => s.status, 'status', LiveChatStatus.idle)
              .having(
                (s) => s.assistantMessages,
                'assistantMessages',
                [assistantMessage],
              ),
        ],
      );

      blocTest<LiveChatBloc, LiveChatState>(
        'accumulates liveToolCalls on tool call start events',
        setUp: () {
          when(
            () => anthropicRepository.chatStream(
              messages: any(named: 'messages'),
              extraTools: any(named: 'extraTools'),
              maxTokens: any(named: 'maxTokens'),
            ),
          ).thenAnswer(
            (_) => fakeStream([
              const ChatStreamToolCallStartEvent('get_current_datetime'),
              ChatStreamCompleteEvent([assistantMessage]),
            ]),
          );
        },
        build: buildBloc,
        act: (bloc) => bloc.add(LiveChatSubmitted(messages: messages)),
        expect: () => [
          isA<LiveChatState>().having(
            (s) => s.status,
            'status',
            LiveChatStatus.loading,
          ),
          isA<LiveChatState>().having(
            (s) => s.liveToolCalls,
            'liveToolCalls',
            ['get_current_datetime'],
          ),
          isA<LiveChatState>()
              .having((s) => s.status, 'status', LiveChatStatus.idle)
              .having(
                (s) => s.assistantMessages,
                'assistantMessages',
                [assistantMessage],
              ),
        ],
      );

      blocTest<LiveChatBloc, LiveChatState>(
        'downloads file images and includes them in idle state',
        setUp: () {
          when(
            () => anthropicRepository.chatStream(
              messages: any(named: 'messages'),
              extraTools: any(named: 'extraTools'),
              maxTokens: any(named: 'maxTokens'),
            ),
          ).thenAnswer(
            (_) => fakeStream([
              const ChatStreamFileOutputEvent('file-123'),
              ChatStreamCompleteEvent([assistantMessage]),
            ]),
          );
          when(
            () => anthropicRepository.downloadFile(any()),
          ).thenAnswer((_) async => Uint8List.fromList([1, 2, 3]));
        },
        build: buildBloc,
        act: (bloc) => bloc.add(LiveChatSubmitted(messages: messages)),
        expect: () => [
          isA<LiveChatState>().having(
            (s) => s.status,
            'status',
            LiveChatStatus.loading,
          ),
          isA<LiveChatState>()
              .having((s) => s.status, 'status', LiveChatStatus.idle)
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
