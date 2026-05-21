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
            state.assistantMessage != null) {
          scrollController.scrollToBottom();
        }
      },
      child: Column(
        children: [
          Expanded(
            child: BlocSelector<ChatBloc, ChatState, List<InputMessage>>(
              selector: (state) => state.messages,
              builder: (context, messages) {
                if (messages.isEmpty) {
                  return const Center(child: Text('Start a conversation'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  controller: scrollController,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];

                    if (message.hasToolUseBlocks) {
                      return ToolCallBubble(message: message);
                    }

                    if (message.isToolResultMessage) {
                      return ToolResultBubble(message: message);
                    }

                    return MessageBubble(message: message);
                  },
                );
              },
            ),
          ),
          BlocSelector<NormalChatBloc, NormalChatState, NormalChatStatus>(
            selector: (state) => state.status,
            builder: (context, status) => switch (status) {
              NormalChatStatus.loading => const LinearProgressIndicator(),
              _ => const SizedBox.shrink(),
            },
          ),
        ],
      ),
    );
  }
}
