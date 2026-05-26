part of 'live_chat_bloc.dart';

enum LiveChatStatus { idle, loading, failure }

class LiveChatState {
  const LiveChatState({
    this.status = LiveChatStatus.idle,
    this.liveText = '',
    this.liveToolCalls = const [],
    this.citations = const [],
    this.assistantMessage,
  });

  final LiveChatStatus status;
  final String liveText;
  final List<String> liveToolCalls;
  final List<Citation> citations;
  final InputMessage? assistantMessage;

  LiveChatState copyWith({
    LiveChatStatus? status,
    String? liveText,
    List<String>? liveToolCalls,
    List<Citation>? citations,
    InputMessage? assistantMessage,
  }) {
    return LiveChatState(
      status: status ?? this.status,
      liveText: liveText ?? this.liveText,
      liveToolCalls: liveToolCalls ?? this.liveToolCalls,
      citations: citations ?? this.citations,
      assistantMessage: assistantMessage ?? this.assistantMessage,
    );
  }
}
