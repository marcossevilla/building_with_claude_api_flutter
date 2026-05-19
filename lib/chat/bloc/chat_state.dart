part of 'chat_bloc.dart';

enum ChatStatus {
  idle,
  loading,
  failure,
}

class ChatState {
  const ChatState({
    this.status = ChatStatus.idle,
    this.messages = const [],
    this.liveText = '',
    this.liveToolCalls = const [],
    this.useLive = false,
  });

  final ChatStatus status;
  final List<InputMessage> messages;

  /// Accumulates streamed text delta fragments while [status] is
  /// [ChatStatus.loading] and [useLive] is `true`. Cleared to an empty
  /// string once streaming completes and the assistant message is committed.
  final String liveText;

  /// Accumulates tool names seen during the current live stream while [status]
  /// is [ChatStatus.loading] and [useLive] is `true`. Reset to `[]` once
  /// streaming completes or fails.
  final List<String> liveToolCalls;

  /// When `true`, [ChatLiveSubmitted] is used instead of [ChatNormalSubmitted],
  /// routing through [AnthropicRepository.chatStream].
  final bool useLive;

  ChatState copyWith({
    ChatStatus? status,
    List<InputMessage>? messages,
    String? liveText,
    List<String>? liveToolCalls,
    bool? useLive,
  }) {
    return ChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      liveText: liveText ?? this.liveText,
      liveToolCalls: liveToolCalls ?? this.liveToolCalls,
      useLive: useLive ?? this.useLive,
    );
  }
}
