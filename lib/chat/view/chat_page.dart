import 'dart:async';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/chat/chat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChatBloc(
        anthropicRepository: context.read<AnthropicRepository>(),
      ),
      child: const ChatView(),
    );
  }
}

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  late final TextEditingController textController;
  late final ScrollController scrollController;

  @override
  void initState() {
    super.initState();
    textController = TextEditingController();
    scrollController = ScrollController();
  }

  @override
  void dispose() {
    textController.dispose();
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
    return BlocListener<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state.status == ChatStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Something went wrong.')),
          );
        }
        scrollToBottom();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Chat')),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<ChatBloc, ChatState>(
                buildWhen: (prev, curr) => prev.messages != curr.messages,
                builder: (context, state) {
                  if (state.messages.isEmpty) {
                    return const Center(child: Text('Start a conversation'));
                  }

                  return ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: state.messages.length,
                    itemBuilder: (context, index) {
                      final message = state.messages[index];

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
            BlocBuilder<ChatBloc, ChatState>(
              buildWhen: (prev, curr) => prev.status != curr.status,
              builder: (context, state) {
                if (state.status == ChatStatus.loading) {
                  return const LinearProgressIndicator();
                }
                return const SizedBox.shrink();
              },
            ),
            BlocBuilder<ChatBloc, ChatState>(
              buildWhen: (prev, curr) => prev.status != curr.status,
              builder: (context, state) {
                return ChatInput(
                  controller: textController,
                  isLoading: state.status == ChatStatus.loading,
                  onSubmit: () {
                    final text = textController.text.trim();
                    if (text.isEmpty) return;
                    textController.clear();

                    context.read<ChatBloc>()
                      ..add(MessageAdded.user(text))
                      ..add(const ChatSubmitted());
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

extension on InputMessage {
  /// Returns true when the message consists only of [ToolResultInputBlock]s.
  bool get isToolResultMessage {
    if (content is BlocksMessageContent) {
      final content = this.content as BlocksMessageContent;
      return content.blocks.isNotEmpty &&
          content.blocks.every((b) => b is ToolResultInputBlock);
    }
    return false;
  }

  /// Returns true when the message contains at least one [ToolUseInputBlock].
  bool get hasToolUseBlocks {
    if (content is BlocksMessageContent) {
      final content = this.content as BlocksMessageContent;
      return content.blocks.any((b) => b is ToolUseInputBlock);
    }
    return false;
  }
}
