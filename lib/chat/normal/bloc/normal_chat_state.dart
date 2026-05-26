part of 'normal_chat_bloc.dart';

enum NormalChatStatus { idle, loading, failure }

class NormalChatState {
  const NormalChatState({
    this.status = NormalChatStatus.idle,
    this.citations = const [],
    this.assistantMessage,
  });

  final NormalChatStatus status;
  final List<Citation> citations;
  final InputMessage? assistantMessage;

  NormalChatState copyWith({
    NormalChatStatus? status,
    List<Citation>? citations,
    InputMessage? assistantMessage,
  }) {
    return NormalChatState(
      status: status ?? this.status,
      citations: citations ?? this.citations,
      assistantMessage: assistantMessage ?? this.assistantMessage,
    );
  }
}
