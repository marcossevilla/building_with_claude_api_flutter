import 'dart:convert';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/chat/chat.dart';
import 'package:building_with_claude_api_flutter/chat/live/live.dart';
import 'package:building_with_claude_api_flutter/chat/normal/normal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({this.assetLoader, super.key});

  final AssetLoader? assetLoader;

  @override
  Widget build(BuildContext context) {
    final repository = context.read<AnthropicRepository>();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ChatBloc(
            assetLoader: assetLoader ?? rootBundle.load,
            anthropicRepository: repository,
          ),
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

  DemoImage? selectedImage;
  DemoDocument? selectedDocument;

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
      selectedDocument = null;
      selectedImage = image;
    });
    textController.text = image.suggestedPrompt;
  }

  void clearImage() {
    setState(() => selectedImage = null);
  }

  void onDocumentSelected(DemoDocument document) {
    setState(() {
      selectedDocument = document;
      selectedImage = null;
    });
    textController.text = document.suggestedPrompt;
  }

  void clearDocument() {
    setState(() => selectedDocument = null);
  }

  void onSubmit() {
    final text = textController.text.trim();

    final event = switch ((selectedImage, selectedDocument)) {
      (final image?, _) => ImageSubmitted(image: image, text: text),
      (_, final doc?) => DocumentSubmitted(document: doc, text: text),
      _ => TextSubmitted(text: text),
    };

    context.read<ChatBloc>().add(event);

    textController.clear();

    setState(() {
      selectedImage = null;
      selectedDocument = null;
    });
  }

  List<ToolDefinition> extraToolsFromMessages(List<InputMessage> messages) {
    if (messages.isEmpty) return const [];
    final last = messages.last;
    if (last.content is! BlocksMessageContent) return const [];
    final blocks = (last.content as BlocksMessageContent).blocks;
    if (blocks.any((b) => b is ContainerUploadInputBlock)) {
      return [
        ToolDefinition.builtIn(
          BuiltInTool.codeExecution(type: 'code_execution_20260120'),
        ),
      ];
    }
    return const [];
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
            final extraTools = extraToolsFromMessages(state.messages);
            // Code execution responses can be large; bump the token budget.
            final maxTokens = extraTools.isNotEmpty ? 16000 : null;

            if (state.useLive) {
              return context.read<LiveChatBloc>().add(
                LiveChatSubmitted(
                  messages: state.messages,
                  maxTokens: maxTokens,
                  extraTools: extraTools,
                ),
              );
            }

            return context.read<NormalChatBloc>().add(
              NormalChatSubmitted(
                messages: state.messages,
                maxTokens: maxTokens,
                extraTools: extraTools,
              ),
            );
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

            for (final bytes in state.fileImages) {
              context.read<ChatBloc>().add(
                ChatMessageReceived(
                  message: InputMessage.assistantBlocks([
                    InputContentBlock.image(
                      ImageSource.base64(
                        data: base64Encode(bytes),
                        mediaType: ImageMediaType.png,
                      ),
                    ),
                  ]),
                ),
              );
            }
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

            for (final bytes in state.fileImages) {
              context.read<ChatBloc>().add(
                ChatMessageReceived(
                  message: InputMessage.assistantBlocks([
                    InputContentBlock.image(
                      ImageSource.base64(
                        data: base64Encode(bytes),
                        mediaType: ImageMediaType.png,
                      ),
                    ),
                  ]),
                ),
              );
            }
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
              onSubmit: onSubmit,
              isLoading: isLoading,
              controller: textController,
              selectedImage: selectedImage,
              onImageCleared: clearImage,
              onImageSelected: onImageSelected,
              selectedDocument: selectedDocument,
              onDocumentCleared: clearDocument,
              onDocumentSelected: onDocumentSelected,
            ),
          ],
        ),
      ),
    );
  }
}
