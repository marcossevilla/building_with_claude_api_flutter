part of 'live_chat_bloc.dart';

sealed class LiveChatEvent {
  const LiveChatEvent();
}

final class LiveChatSubmitted extends LiveChatEvent {
  const LiveChatSubmitted({required this.messages});

  final List<InputMessage> messages;
}
