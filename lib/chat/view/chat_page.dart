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
          create: (_) => LiveChatBloc(anthropicRepository: repository),
        ),
        BlocProvider(
          create: (_) => NormalChatBloc(anthropicRepository: repository),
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
  DemoPdf? selectedPdf;
  DemoImage? selectedImage;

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

  void onImageSelected(DemoImage image) {
    setState(() {
      selectedPdf = null;
      selectedImage = image;
    });
    textController.text = image.suggestedPrompt;
  }

  void clearImage() {
    setState(() => selectedImage = null);
  }

  void onPdfSelected(DemoPdf pdf) {
    setState(() {
      selectedPdf = pdf;
      selectedImage = null;
    });
    textController.text = pdf.suggestedPrompt;
  }

  void clearPdf() {
    setState(() => selectedPdf = null);
  }

  void onSubmit() {
    final text = textController.text.trim();

    context.read<ChatBloc>().add(
      switch ((selectedImage, selectedPdf)) {
        (final image?, _) => ImageSubmitted(image: image, text: text),
        (_, final pdf?) => PdfSubmitted(pdf: pdf, text: text),
        _ => TextSubmitted(text: text),
      },
    );

    textController.clear();

    setState(() {
      selectedImage = null;
      selectedPdf = null;
    });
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

    return MultiBlocListener(
      listeners: [
        BlocListener<ChatBloc, ChatState>(
          listenWhen: (_, curr) => curr.status == ChatStatus.submitting,
          listener: (context, state) {
            if (state.useLive) {
              context.read<LiveChatBloc>().add(
                LiveChatSubmitted(messages: state.messages),
              );
            } else {
              context.read<NormalChatBloc>().add(
                NormalChatSubmitted(messages: state.messages),
              );
            }
          },
        ),
        BlocListener<LiveChatBloc, LiveChatState>(
          listenWhen: (prev, curr) =>
              prev.status == LiveChatStatus.loading &&
              curr.status == LiveChatStatus.idle &&
              curr.assistantMessage != null,
          listener: (context, state) {
            context.read<ChatBloc>().add(
              ChatMessageReceived(message: state.assistantMessage!),
            );
          },
        ),
        BlocListener<NormalChatBloc, NormalChatState>(
          listenWhen: (prev, curr) =>
              prev.status == NormalChatStatus.loading &&
              curr.status == NormalChatStatus.idle &&
              curr.assistantMessage != null,
          listener: (context, state) {
            context.read<ChatBloc>().add(
              ChatMessageReceived(message: state.assistantMessage!),
            );
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Chat'),
          actions: [
            BlocSelector<ChatBloc, ChatState, bool>(
              selector: (state) => state.useLive,
              builder: (context, useLive) => ChatModeToggle(
                useLive: useLive,
                enabled: !isLoading,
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
              isLoading: isLoading,
              controller: textController,
              onSubmit: onSubmit,
              selectedImage: selectedImage,
              onImageCleared: clearImage,
              onImageSelected: onImageSelected,
              selectedPdf: selectedPdf,
              onPdfCleared: clearPdf,
              onPdfSelected: onPdfSelected,
            ),
          ],
        ),
      ),
    );
  }
}
