part of 'chat_bloc.dart';

class ChatState {
  const ChatState({
    this.messages = const [],
    this.useLive = false,
  });

  final List<InputMessage> messages;

  /// When `true`, the live (streaming) sub-feature is shown;
  /// otherwise the normal (Future-based) sub-feature is shown.
  final bool useLive;

  ChatState copyWith({
    List<InputMessage>? messages,
    bool? useLive,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      useLive: useLive ?? this.useLive,
    );
  }
}
