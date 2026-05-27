import 'dart:typed_data';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:building_with_claude_api_flutter/chat/chat.dart';
import 'package:building_with_claude_api_flutter/chat/live/live.dart';
import 'package:building_with_claude_api_flutter/chat/normal/normal.dart';
import 'package:building_with_claude_api_flutter/chat/view/chat_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockChatBloc extends MockBloc<ChatEvent, ChatState>
    implements ChatBloc {}

class _MockLiveChatBloc extends MockBloc<LiveChatEvent, LiveChatState>
    implements LiveChatBloc {}

class _MockNormalChatBloc extends MockBloc<NormalChatEvent, NormalChatState>
    implements NormalChatBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const ChatModeToggled());
  });

  group('ChatView', () {
    late _MockChatBloc chatBloc;
    late _MockLiveChatBloc liveChatBloc;
    late _MockNormalChatBloc normalChatBloc;

    setUp(() {
      chatBloc = _MockChatBloc();
      liveChatBloc = _MockLiveChatBloc();
      normalChatBloc = _MockNormalChatBloc();

      whenListen(
        chatBloc,
        const Stream<ChatState>.empty(),
        initialState: const ChatState(),
      );
      whenListen(
        liveChatBloc,
        const Stream<LiveChatState>.empty(),
        initialState: const LiveChatState(),
      );
      whenListen(
        normalChatBloc,
        const Stream<NormalChatState>.empty(),
        initialState: const NormalChatState(),
      );
    });

    Widget buildSubject() => MultiBlocProvider(
      providers: [
        BlocProvider<ChatBloc>.value(value: chatBloc),
        BlocProvider<LiveChatBloc>.value(value: liveChatBloc),
        BlocProvider<NormalChatBloc>.value(value: normalChatBloc),
      ],
      child: const ChatView(),
    );

    testWidgets('renders Scaffold with Chat title', (tester) async {
      await tester.pumpApp(buildSubject());

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.text('Chat'), findsOneWidget);
    });

    group('LiveChatBloc listener', () {
      testWidgets(
        'dispatches ChatMessageReceived when loading → idle with assistantMessage',
        (tester) async {
          final assistantMessage = InputMessage.assistant('Reply');

          whenListen(
            liveChatBloc,
            Stream.fromIterable([
              const LiveChatState(status: LiveChatStatus.loading),
              LiveChatState(
                status: LiveChatStatus.idle,
                assistantMessage: assistantMessage,
              ),
            ]),
            initialState: const LiveChatState(),
          );

          await tester.pumpApp(buildSubject());
          await tester.pump();

          verify(
            () => chatBloc.add(any(that: isA<ChatMessageReceived>())),
          ).called(1);
        },
      );

      testWidgets(
        'dispatches ChatMessageReceived for each fileImage on loading → idle',
        (tester) async {
          final imageBytes = Uint8List.fromList([1, 2, 3]);
          final assistantMessage = InputMessage.assistant('Done');

          whenListen(
            liveChatBloc,
            Stream.fromIterable([
              const LiveChatState(status: LiveChatStatus.loading),
              LiveChatState(
                status: LiveChatStatus.idle,
                assistantMessage: assistantMessage,
                fileImages: [imageBytes],
              ),
            ]),
            initialState: const LiveChatState(),
          );

          await tester.pumpApp(buildSubject());
          await tester.pump();

          // 1 for assistantMessage + 1 for the file image
          verify(
            () => chatBloc.add(any(that: isA<ChatMessageReceived>())),
          ).called(2);
        },
      );
    });

    group('NormalChatBloc listener', () {
      testWidgets(
        'dispatches ChatMessageReceived when loading → idle with assistantMessage',
        (tester) async {
          final assistantMessage = InputMessage.assistant('Normal reply');

          whenListen(
            normalChatBloc,
            Stream.fromIterable([
              const NormalChatState(status: NormalChatStatus.loading),
              NormalChatState(
                status: NormalChatStatus.idle,
                assistantMessage: assistantMessage,
              ),
            ]),
            initialState: const NormalChatState(),
          );

          await tester.pumpApp(buildSubject());
          await tester.pump();

          verify(
            () => chatBloc.add(any(that: isA<ChatMessageReceived>())),
          ).called(1);
        },
      );

      testWidgets(
        'dispatches ChatMessageReceived for each fileImage on loading → idle',
        (tester) async {
          final imageBytes = Uint8List.fromList([1, 2, 3]);
          final assistantMessage = InputMessage.assistant('Done');

          whenListen(
            normalChatBloc,
            Stream.fromIterable([
              const NormalChatState(status: NormalChatStatus.loading),
              NormalChatState(
                status: NormalChatStatus.idle,
                assistantMessage: assistantMessage,
                fileImages: [imageBytes],
              ),
            ]),
            initialState: const NormalChatState(),
          );

          await tester.pumpApp(buildSubject());
          await tester.pump();

          // 1 for assistantMessage + 1 for the file image
          verify(
            () => chatBloc.add(any(that: isA<ChatMessageReceived>())),
          ).called(2);
        },
      );
    });
  });
}
