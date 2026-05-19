import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/chat/chat.dart';
import 'package:building_with_claude_api_flutter/chat/live/live.dart';
import 'package:building_with_claude_api_flutter/chat/normal/normal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = context.read<AnthropicRepository>();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ChatBloc(),
        ),
        BlocProvider(
          create: (_) => NormalChatBloc(anthropicRepository: repository),
        ),
        BlocProvider(
          create: (_) => LiveChatBloc(anthropicRepository: repository),
        ),
      ],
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

  @override
  void initState() {
    super.initState();
    textController = TextEditingController();
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final useLive = context.select<ChatBloc, bool>(
      (bloc) => bloc.state.useLive,
    );

    final isLoading = useLive
        ? context.select<LiveChatBloc, bool>(
            (bloc) => bloc.state.status == LiveChatStatus.loading,
          )
        : context.select<NormalChatBloc, bool>(
            (bloc) => bloc.state.status == NormalChatStatus.loading,
          );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        actions: [
          BlocSelector<ChatBloc, ChatState, bool>(
            selector: (state) => state.useLive,
            builder: (context, useLive) => ChatModeToggle(
              enabled: !isLoading,
              useLive: useLive,
              onChanged: (_) {
                context.read<ChatBloc>().add(const ChatModeToggled());
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: useLive ? 1 : 0,
              children: const [
                NormalChatView(),
                LiveChatView(),
              ],
            ),
          ),
          BlocSelector<ChatBloc, ChatState, List<InputMessage>>(
            selector: (state) => state.messages,
            builder: (context, messages) => ChatInput(
              controller: textController,
              isLoading: isLoading,
              onSubmit: () {
                final text = textController.text.trim();
                if (text.isEmpty) return;
                textController.clear();

                context.read<ChatBloc>().add(MessageAdded.user(text));

                if (useLive) {
                  return context.read<LiveChatBloc>().add(
                    LiveChatSubmitted(
                      messages: [...messages, InputMessage.user(text)],
                    ),
                  );
                }

                return context.read<NormalChatBloc>().add(
                  NormalChatSubmitted(
                    messages: [...messages, InputMessage.user(text)],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
