part of 'live_chat_bloc.dart';

enum LiveChatStatus { idle, loading, failure }

class LiveChatState {
  const LiveChatState({
    this.status = LiveChatStatus.idle,
    this.liveText = '',
    this.liveToolCalls = const [],
    this.assistantMessage,
  });

  final LiveChatStatus status;
  final String liveText;
  final List<String> liveToolCalls;
  final InputMessage? assistantMessage;

  LiveChatState copyWith({
    LiveChatStatus? status,
    String? liveText,
    List<String>? liveToolCalls,
    InputMessage? assistantMessage,
  }) {
    return LiveChatState(
      status: status ?? this.status,
      liveText: liveText ?? this.liveText,
      liveToolCalls: liveToolCalls ?? this.liveToolCalls,
      assistantMessage: assistantMessage ?? this.assistantMessage,
    );
  }
}
