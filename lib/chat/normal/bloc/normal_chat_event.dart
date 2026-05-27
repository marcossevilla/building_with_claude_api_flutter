part of 'normal_chat_bloc.dart';

sealed class NormalChatEvent {
  const NormalChatEvent();
}

final class NormalChatSubmitted extends NormalChatEvent {
  const NormalChatSubmitted({
    required this.messages,
    this.maxTokens,
    this.extraTools = const [],
  });

  final int? maxTokens;
  final List<InputMessage> messages;
  final List<ToolDefinition> extraTools;
}
