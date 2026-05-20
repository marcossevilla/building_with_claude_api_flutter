part of 'chat_bloc.dart';

/// Status of the [ChatBloc].
///
/// `submitting` is a transient status emitted after a user message has been
/// built and stored as [ChatState.pendingMessage]. Listeners use it to route
/// the submission to either `LiveChatBloc` or `NormalChatBloc`.
enum ChatStatus { idle, submitting }

class ChatState {
  const ChatState({
    this.useLive = false,
    this.status = ChatStatus.idle,
    this.pendingMessage,
  });

  /// When `true`, the live (streaming) sub-feature is shown;
  /// otherwise the normal (Future-based) sub-feature is shown.
  final bool useLive;

  /// Reflects the current submission lifecycle.
  ///
  /// Transitions to [ChatStatus.submitting] once a user message is built,
  /// then immediately resets to [ChatStatus.idle].
  final ChatStatus status;

  /// The most recently built user message, available while
  /// [status] is [ChatStatus.submitting].
  ///
  /// Sub-blocs receive this message and append it to their own history.
  final InputMessage? pendingMessage;

  ChatState copyWith({
    bool? useLive,
    ChatStatus? status,
    InputMessage? pendingMessage,
  }) {
    return ChatState(
      useLive: useLive ?? this.useLive,
      status: status ?? this.status,
      pendingMessage: pendingMessage ?? this.pendingMessage,
    );
  }
}
