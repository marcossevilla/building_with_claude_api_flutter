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

/// Submits the current message history using the non-streaming [Future]-based
/// [AnthropicRepository.chat] method.
final class ChatNormalSubmitted extends ChatEvent {
  const ChatNormalSubmitted();
}

/// Submits the current message history using the [Stream]-based
/// [AnthropicRepository.chatStream] method, surfacing incremental text deltas
/// in [ChatState.liveText] as they arrive.
final class ChatLiveSubmitted extends ChatEvent {
  const ChatLiveSubmitted();
}

/// Toggles between live and normal interaction modes.
final class ChatModeToggled extends ChatEvent {
  const ChatModeToggled();
}
