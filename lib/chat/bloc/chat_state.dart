part of 'chat_bloc.dart';

enum ChatStatus { idle, submitting }

class ChatState {
  const ChatState({
    this.status = ChatStatus.idle,
    this.useLive = false,
    this.messages = const [],
  });

  final ChatStatus status;
  final bool useLive;
  final List<InputMessage> messages;

  ChatState copyWith({
    ChatStatus? status,
    bool? useLive,
    List<InputMessage>? messages,
  }) {
    return ChatState(
      status: status ?? this.status,
      useLive: useLive ?? this.useLive,
      messages: messages ?? this.messages,
    );
  }
}
