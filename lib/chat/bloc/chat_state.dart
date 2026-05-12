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
  });

  final ChatStatus status;
  final List<InputMessage> messages;

  ChatState copyWith({
    ChatStatus? status,
    List<InputMessage>? messages,
  }) {
    return ChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
    );
  }
}
