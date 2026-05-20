part of 'normal_chat_bloc.dart';

enum NormalChatStatus { idle, loading, failure }

class NormalChatState {
  const NormalChatState({
    this.status = NormalChatStatus.idle,
    this.messages = const [],
  });

  final NormalChatStatus status;

  /// The full conversation history managed by this bloc.
  ///
  /// Accumulates both user and assistant [InputMessage]s over the lifetime
  /// of the feature. Starts empty and grows with each successful round-trip.
  final List<InputMessage> messages;

  NormalChatState copyWith({
    NormalChatStatus? status,
    List<InputMessage>? messages,
  }) {
    return NormalChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
    );
  }
}
