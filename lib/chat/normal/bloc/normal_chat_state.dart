part of 'normal_chat_bloc.dart';

enum NormalChatStatus { idle, loading, failure }

class NormalChatState {
  const NormalChatState({
    this.status = NormalChatStatus.idle,
    this.respondedMessages = const [],
  });

  final NormalChatStatus status;

  /// The full updated message list returned by the API after a successful
  /// [NormalChatSubmitted] event. Empty until the first successful response.
  final List<InputMessage> respondedMessages;

  NormalChatState copyWith({
    NormalChatStatus? status,
    List<InputMessage>? respondedMessages,
  }) {
    return NormalChatState(
      status: status ?? this.status,
      respondedMessages: respondedMessages ?? this.respondedMessages,
    );
  }
}
