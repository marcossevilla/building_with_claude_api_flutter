import 'dart:async';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/chat/chat.dart';
import 'package:building_with_claude_api_flutter/chat/live/live.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LiveChatView extends StatefulWidget {
  const LiveChatView({super.key});

  @override
  State<LiveChatView> createState() => _LiveChatViewState();
}

class _LiveChatViewState extends State<LiveChatView> {
  late final ScrollController scrollController;

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        unawaited(
          scrollController.animateTo(
            scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LiveChatBloc, LiveChatState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.liveText != curr.liveText,
      listener: (context, state) {
        if (state.status == LiveChatStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Something went wrong.')),
          );
        }

        if (state.status == LiveChatStatus.idle &&
            state.assistantText.isNotEmpty) {
          context.read<ChatBloc>().add(
            MessageAdded.assistant(state.assistantText),
          );
        }

        scrollToBottom();
      },
      child: BlocBuilder<ChatBloc, ChatState>(
        builder: (context, chatState) {
          return BlocBuilder<LiveChatBloc, LiveChatState>(
            builder: (context, liveState) {
              final isStreaming = liveState.status == LiveChatStatus.loading;
              final itemCount =
                  chatState.messages.length + (isStreaming ? 1 : 0);

              if (itemCount == 0) {
                return const Center(child: Text('Start a conversation'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                controller: scrollController,
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  if (isStreaming && index == chatState.messages.length) {
                    return StreamingBubble(
                      text: liveState.liveText,
                      toolCalls: liveState.liveToolCalls,
                    );
                  }

                  final message = chatState.messages[index];

                  if (message.isToolResultMessage) {
                    return ToolResultBubble(message: message);
                  }

                  if (message.hasToolUseBlocks) {
                    return ToolCallBubble(message: message);
                  }

                  return MessageBubble(message: message);
                },
              );
            },
          );
        },
      ),
    );
  }
}

extension on InputMessage {
  bool get isToolResultMessage {
    if (content is BlocksMessageContent) {
      final content = this.content as BlocksMessageContent;
      return content.blocks.isNotEmpty &&
          content.blocks.every((b) => b is ToolResultInputBlock);
    }
    return false;
  }

  bool get hasToolUseBlocks {
    if (content is BlocksMessageContent) {
      final content = this.content as BlocksMessageContent;
      return content.blocks.any((b) => b is ToolUseInputBlock);
    }
    return false;
  }
}
