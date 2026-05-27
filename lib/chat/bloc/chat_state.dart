part of 'chat_bloc.dart';

enum ChatStatus { idle, submitting }

class ChatState {
  const ChatState({
    this.status = ChatStatus.idle,
    this.useLive = false,
    this.messages = const [],
    this.extraTools = const [],
  });

  final ChatStatus status;
  final bool useLive;
  final List<InputMessage> messages;
  final List<ToolDefinition> extraTools;

  ChatState copyWith({
    ChatStatus? status,
    bool? useLive,
    List<InputMessage>? messages,
    List<ToolDefinition>? extraTools,
  }) {
    return ChatState(
      status: status ?? this.status,
      useLive: useLive ?? this.useLive,
      messages: messages ?? this.messages,
      extraTools: extraTools ?? this.extraTools,
    );
  }
}
