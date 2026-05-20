part of 'normal_chat_bloc.dart';

sealed class NormalChatEvent {
  const NormalChatEvent();
}

/// Submits a single [message] using the non-streaming
/// [AnthropicRepository.chat] Future-based method.
///
/// The bloc appends [message] to its own history before calling the API,
/// and replaces its history with the full list returned by the API —
/// which includes both the submitted message and the assistant response.
final class NormalChatSubmitted extends NormalChatEvent {
  const NormalChatSubmitted({required this.message});

  final InputMessage message;
}
