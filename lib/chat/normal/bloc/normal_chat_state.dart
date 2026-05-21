part of 'normal_chat_bloc.dart';

enum NormalChatStatus { idle, loading, failure }

class NormalChatState {
  const NormalChatState({
    this.status = NormalChatStatus.idle,
    this.assistantMessage,
  });

  final NormalChatStatus status;
  final InputMessage? assistantMessage;

  NormalChatState copyWith({
    NormalChatStatus? status,
    InputMessage? assistantMessage,
  }) {
    return NormalChatState(
      status: status ?? this.status,
      assistantMessage: assistantMessage ?? this.assistantMessage,
    );
  }
}
