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

  @override
  Widget build(BuildContext context) {
    final messages = context.select<ChatBloc, List<InputMessage>>(
      (bloc) => bloc.state.messages,
    );

    return BlocConsumer<LiveChatBloc, LiveChatState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.liveText != curr.liveText,
      listener: (context, state) {
        if (state.status == LiveChatStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Something went wrong.')),
          );
        }

        scrollController.scrollToBottom();
      },

      builder: (context, liveState) {
        final isStreaming = liveState.status == LiveChatStatus.loading;
        final hasCitations = !isStreaming && liveState.citations.isNotEmpty;
        final itemCount =
            messages.length + (isStreaming || hasCitations ? 1 : 0);

        if (itemCount == 0) {
          return const Center(child: Text('Start a conversation'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          controller: scrollController,
          itemCount: itemCount,
          itemBuilder: (context, index) {
            if (index == messages.length) {
              if (isStreaming) {
                return StreamingBubble(
                  text: liveState.liveText,
                  toolCalls: liveState.liveToolCalls,
                );
              }

              return CitationsBubble(
                citations: liveState.citations,
              );
            }

            final message = messages[index];

            if (message.isToolResultMessage) {
              return ToolResultBubble(messageContent: message.content);
            }

            if (message.hasToolUseBlocks) {
              return ToolCallBubble(message: message);
            }

            return MessageBubble(message: message);
          },
        );
      },
    );
  }
}
