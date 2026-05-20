part of 'live_chat_bloc.dart';

enum LiveChatStatus { idle, loading, failure }

class LiveChatState {
  const LiveChatState({
    this.status = LiveChatStatus.idle,
    this.messages = const [],
    this.liveText = '',
    this.liveToolCalls = const [],
  });

  final LiveChatStatus status;

  /// The full conversation history managed by this bloc.
  ///
  /// Accumulates both user and assistant [InputMessage]s over the lifetime
  /// of the feature. The user message is appended immediately when the event
  /// is received; the assistant message is appended once streaming completes.
  final List<InputMessage> messages;

  /// In-progress streamed text for the current assistant turn.
  ///
  /// Reset to empty after streaming completes and the final assistant
  /// message is appended to [messages].
  final String liveText;

  final List<String> liveToolCalls;

  LiveChatState copyWith({
    LiveChatStatus? status,
    List<InputMessage>? messages,
    String? liveText,
    List<String>? liveToolCalls,
  }) {
    return LiveChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      liveText: liveText ?? this.liveText,
      liveToolCalls: liveToolCalls ?? this.liveToolCalls,
    );
  }
}
