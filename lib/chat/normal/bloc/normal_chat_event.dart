part of 'normal_chat_bloc.dart';

sealed class NormalChatEvent {
  const NormalChatEvent();
}

final class NormalChatSubmitted extends NormalChatEvent {
  const NormalChatSubmitted({required this.messages});

  final List<InputMessage> messages;
}
