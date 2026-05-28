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
    return BlocConsumer<NormalChatBloc, NormalChatState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == NormalChatStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Something went wrong.')),
          );
        }

        if (state.status == NormalChatStatus.idle &&
            state.assistantMessages.isNotEmpty) {
          scrollController.scrollToBottom();
        }
      },
      builder: (context, state) {
        return Column(
          children: [
            Expanded(
              child: ChatHistory(
                scrollController: scrollController,
              ),
            ),
            if (state.status == NormalChatStatus.loading)
              const LinearProgressIndicator(),
          ],
        );
      },
    );
  }
}

class ChatHistory extends StatelessWidget {
  @visibleForTesting
  const ChatHistory({
    required this.scrollController,
    super.key,
  });

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final messages = context.select<ChatBloc, List<InputMessage>>(
      (b) => b.state.messages,
    );

    final citations = context.select<NormalChatBloc, List<Citation>>(
      (b) => b.state.citations,
    );

    if (messages.isEmpty) {
      return const Center(child: Text('Start a conversation'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      controller: scrollController,
      itemCount: messages.length + (citations.isNotEmpty ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == messages.length) {
          return CitationsBubble(citations: citations);
        }

        final message = messages[index];

        if (message.hasToolUseBlocks) {
          return ToolCallBubble(message: message);
        }

        if (message.isToolResultMessage) {
          return ToolResultBubble(messageContent: message.content);
        }

        return MessageBubble(message: message);
      },
    );
  }
}
