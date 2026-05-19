part of 'live_chat_bloc.dart';

enum LiveChatStatus { idle, loading, failure }

class LiveChatState {
  const LiveChatState({
    this.status = LiveChatStatus.idle,
    this.liveText = '',
    this.assistantText = '',
    this.liveToolCalls = const [],
  });

  final LiveChatStatus status;
  final String liveText;
  final String assistantText;
  final List<String> liveToolCalls;

  LiveChatState copyWith({
    LiveChatStatus? status,
    String? liveText,
    String? assistantText,
    List<String>? liveToolCalls,
  }) {
    return LiveChatState(
      status: status ?? this.status,
      liveText: liveText ?? this.liveText,
      assistantText: assistantText ?? this.assistantText,
      liveToolCalls: liveToolCalls ?? this.liveToolCalls,
    );
  }
}
