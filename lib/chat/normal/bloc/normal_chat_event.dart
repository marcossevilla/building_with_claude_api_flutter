part of 'normal_chat_bloc.dart';

sealed class NormalChatEvent {
  const NormalChatEvent();
}

/// Submits [messages] using the non-streaming [AnthropicRepository.chat]
/// Future-based method.
final class NormalChatSubmitted extends NormalChatEvent {
  const NormalChatSubmitted({required this.messages});

  /// The full message history to send (including the new user message).
  final List<InputMessage> messages;
}
