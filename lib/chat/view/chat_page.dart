import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/chat/chat.dart';
import 'package:building_with_claude_api_flutter/chat/live/live.dart';
import 'package:building_with_claude_api_flutter/chat/normal/normal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = context.read<AnthropicRepository>();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ChatBloc(assetLoader: rootBundle.load),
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
  late final TextEditingController _textController;
  DemoImage? _selectedImage;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onImageSelected(DemoImage image) {
    setState(() => _selectedImage = image);
    _textController.text = image.suggestedPrompt;
  }

  void _clearImage() {
    setState(() => _selectedImage = null);
  }

  void _onSubmit() {
    context.read<ChatBloc>().add(
      ChatSubmitted(
        text: _textController.text.trim(),
        image: _selectedImage,
      ),
    );
    _textController.clear();
    setState(() => _selectedImage = null);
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

    return BlocListener<ChatBloc, ChatState>(
      listenWhen: (_, curr) => curr.status == ChatStatus.submitting,
      listener: (context, state) {
        final message = state.pendingMessage!;
        if (state.useLive) {
          context.read<LiveChatBloc>().add(LiveChatSubmitted(message: message));
        } else {
          context
              .read<NormalChatBloc>()
              .add(NormalChatSubmitted(message: message));
        }
      },
      child: Scaffold(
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
            ChatInput(
              controller: _textController,
              isLoading: isLoading,
              selectedImage: _selectedImage,
              onImageSelected: _onImageSelected,
              onImageCleared: _clearImage,
              onSubmit: _onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
