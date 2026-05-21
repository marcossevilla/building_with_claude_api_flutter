part of 'live_chat_bloc.dart';

sealed class LiveChatEvent {
  const LiveChatEvent();
}

/// Submits the full conversation [messages] using the streaming
/// [AnthropicRepository.chatStream] method.
///
/// The caller (ChatPage) appends the user message to the shared history
/// before dispatching this event; [messages] already includes it.
final class LiveChatSubmitted extends LiveChatEvent {
  const LiveChatSubmitted({required this.messages});

  final List<InputMessage> messages;
}
