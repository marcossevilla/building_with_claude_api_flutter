import 'dart:async';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/chat/chat.dart';
import 'package:building_with_claude_api_flutter/chat/normal/normal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NormalChatView extends StatefulWidget {
  const NormalChatView({super.key});

  @override
  State<NormalChatView> createState() => _NormalChatViewState();
}

class _NormalChatViewState extends State<NormalChatView> {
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
    return BlocListener<NormalChatBloc, NormalChatState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == NormalChatStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Something went wrong.')),
          );
        }

        if (state.status == NormalChatStatus.idle &&
            state.respondedMessages.isNotEmpty) {
          final currentMessages = context.read<ChatBloc>().state.messages;
          final newMessages = state.respondedMessages.skip(
            currentMessages.length,
          );

          for (final msg in newMessages) {
            final text = switch (msg.content) {
              TextMessageContent(:final text) => text,
              BlocksMessageContent(:final blocks) =>
                blocks
                    .whereType<TextInputBlock>()
                    .map((b) => b.text)
                    .join('\n'),
            };
            if (text.isNotEmpty) {
              context.read<ChatBloc>().add(MessageAdded.assistant(text));
            }
          }
          scrollToBottom();
        }
      },
      child: Column(
        children: [
          Expanded(
            child: BlocBuilder<ChatBloc, ChatState>(
              builder: (context, chatState) {
                if (chatState.messages.isEmpty) {
                  return const Center(child: Text('Start a conversation'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  controller: scrollController,
                  itemCount: chatState.messages.length,
                  itemBuilder: (context, index) {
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
            ),
          ),
          BlocBuilder<NormalChatBloc, NormalChatState>(
            buildWhen: (prev, curr) => prev.status != curr.status,
            builder: (context, state) {
              if (state.status == NormalChatStatus.loading) {
                return const LinearProgressIndicator();
              }
              return const SizedBox.shrink();
            },
          ),
        ],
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
