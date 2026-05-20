part of 'chat_bloc.dart';

/// Status of the [ChatBloc].
///
/// `submitting` is a transient status emitted after a user message has been
/// appended to `messages`. Listeners use it to route the submission to either
/// `LiveChatBloc` or `NormalChatBloc`.
enum ChatStatus { idle, submitting }

class ChatState {
  const ChatState({
    this.messages = const [],
    this.useLive = false,
    this.status = ChatStatus.idle,
  });

  final List<InputMessage> messages;

  /// When `true`, the live (streaming) sub-feature is shown;
  /// otherwise the normal (Future-based) sub-feature is shown.
  final bool useLive;

  /// Reflects the current submission lifecycle.
  ///
  /// Transitions to [ChatStatus.submitting] once a user message is ready,
  /// then immediately resets to [ChatStatus.idle].
  final ChatStatus status;

  ChatState copyWith({
    List<InputMessage>? messages,
    bool? useLive,
    ChatStatus? status,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      useLive: useLive ?? this.useLive,
      status: status ?? this.status,
    );
  }
}
