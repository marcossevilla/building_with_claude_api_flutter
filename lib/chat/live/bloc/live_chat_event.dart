part of 'live_chat_bloc.dart';

sealed class LiveChatEvent {
  const LiveChatEvent();
}

final class LiveChatSubmitted extends LiveChatEvent {
  const LiveChatSubmitted({
    required this.messages,
    this.extraTools = const [],
    this.maxTokens,
  });

  final List<InputMessage> messages;
  final List<ToolDefinition> extraTools;
  final int? maxTokens;
}
