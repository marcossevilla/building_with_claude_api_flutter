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
                    itemBuilder: (context, index) => MessageBubble(
                      message: state.messages[index],
                    ),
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

class MessageBubble extends StatelessWidget {
  @visibleForTesting
  const MessageBubble({required this.message, super.key});

  final InputMessage message;

  bool get isUser => message.role == MessageRole.user;

  String get text {
    return switch (message.content) {
      TextMessageContent(:final text) => text,
      BlocksMessageContent(:final blocks) =>
        blocks.whereType<TextInputBlock>().map((b) => b.text).join(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
          maxWidth: size.width * .75,
        ),
        decoration: BoxDecoration(
          color: isUser ? colorScheme.primary : colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser
                ? colorScheme.onPrimary
                : colorScheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}

class ChatInput extends StatelessWidget {
  @visibleForTesting
  const ChatInput({
    required this.controller,
    required this.isLoading,
    required this.onSubmit,
    super.key,
  });

  final bool isLoading;
  final VoidCallback onSubmit;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                maxLines: null,
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: isLoading ? null : (_) => onSubmit(),
                decoration: const InputDecoration(
                  hintText: 'Message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: isLoading ? null : onSubmit,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
