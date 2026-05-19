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
    final useLive = context.select<ChatBloc, bool>(
      (bloc) => bloc.state.useLive,
    );

    return BlocListener<ChatBloc, ChatState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.liveText != curr.liveText,
      listener: (context, state) {
        if (state.status == ChatStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Something went wrong.')),
          );
        }
        scrollToBottom();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Chat'),
          actions: [
            BlocBuilder<ChatBloc, ChatState>(
              buildWhen: (prev, curr) =>
                  prev.useLive != curr.useLive || prev.status != curr.status,
              builder: (context, state) {
                return ChatModeToggle(
                  useLive: state.useLive,
                  enabled: state.status != ChatStatus.loading,
                  onChanged: () {
                    context.read<ChatBloc>().add(const ChatModeToggled());
                  },
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<ChatBloc, ChatState>(
                buildWhen: (prev, curr) =>
                    prev.messages != curr.messages ||
                    prev.liveText != curr.liveText ||
                    prev.liveToolCalls != curr.liveToolCalls ||
                    prev.status != curr.status,
                builder: (context, state) {
                  final isStreaming =
                      state.useLive && state.status == ChatStatus.loading;

                  // Total item count: committed messages + optional streaming
                  // bubble at the end while a stream response is in flight.
                  final itemCount =
                      state.messages.length + (isStreaming ? 1 : 0);

                  if (itemCount == 0) {
                    return const Center(child: Text('Start a conversation'));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: itemCount,
                    controller: scrollController,
                    itemBuilder: (context, index) {
                      if (isStreaming && index == state.messages.length) {
                        return StreamingBubble(
                          text: state.liveText,
                          toolCalls: state.liveToolCalls,
                        );
                      }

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
              buildWhen: (prev, curr) =>
                  prev.status != curr.status || prev.useLive != curr.useLive,
              builder: (context, state) {
                // In live mode the live bubble replaces the progress bar,
                // so only show it for the normal (Future-based) mode.
                if (state.status == ChatStatus.loading && !state.useLive) {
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
                      ..add(
                        useLive
                            ? const ChatLiveSubmitted()
                            : const ChatNormalSubmitted(),
                      );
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
