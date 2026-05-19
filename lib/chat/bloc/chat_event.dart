part of 'chat_bloc.dart';

enum InputMessageType { user, assistant }

sealed class ChatEvent {
  const ChatEvent();
}

final class MessageAdded extends ChatEvent {
  const MessageAdded.user(this.message) : type = InputMessageType.user;
  const MessageAdded.assistant(this.message)
    : type = InputMessageType.assistant;

  final String message;
  final InputMessageType type;
}

final class ChatModeToggled extends ChatEvent {
  const ChatModeToggled();
}
