part of 'live_chat_bloc.dart';

sealed class LiveChatEvent {
  const LiveChatEvent();
}

/// Submits a single [message] using the streaming
/// [AnthropicRepository.chatStream] method.
///
/// The bloc appends [message] to its own history before opening the stream,
/// and appends the completed assistant response once streaming finishes.
final class LiveChatSubmitted extends LiveChatEvent {
  const LiveChatSubmitted({required this.message});

  final InputMessage message;
}
