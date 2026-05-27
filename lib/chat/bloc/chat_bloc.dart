import 'dart:convert';
import 'dart:typed_data';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:building_with_claude_api_flutter/chat/models/models.dart';

part 'chat_event.dart';
part 'chat_state.dart';

/// Signature for a function that loads a raw asset by its [key].
typedef AssetLoader = Future<ByteData> Function(String key);

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc({
    required AssetLoader assetLoader,
    required AnthropicRepository anthropicRepository,
  }) : _assetLoader = assetLoader,
       _anthropicRepository = anthropicRepository,
       super(const ChatState()) {
    on<ChatSubmitted>(_onChatSubmitted);
    on<ChatModeToggled>(_onChatModeToggled);
    on<ChatMessageReceived>(_onChatMessageReceived);
  }

  final AssetLoader _assetLoader;
  final AnthropicRepository _anthropicRepository;

  void _onChatModeToggled(
    ChatModeToggled event,
    Emitter<ChatState> emit,
  ) {
    emit(state.copyWith(useLive: !state.useLive));
  }

  void _onChatMessageReceived(
    ChatMessageReceived event,
    Emitter<ChatState> emit,
  ) {
    emit(state.copyWith(messages: [...state.messages, event.message]));
  }

  Future<void> _onChatSubmitted(
    ChatSubmitted event,
    Emitter<ChatState> emit,
  ) async {
    if (event is TextSubmitted && event.text.isEmpty) return;

    final bytes = switch (event) {
      TextSubmitted() => null,
      ImageSubmitted(:final image) => await _assetLoader(image.assetPath),
      DocumentSubmitted(:final document) => await _assetLoader(
        document.assetPath,
      ),
    };

    final fileMetadata = switch (event) {
      DocumentSubmitted(:final document)
          when document.type == DocumentType.csv =>
        await _anthropicRepository.uploadFile(
          bytes: bytes!.buffer.asUint8List(),
          fileName: document.displayName,
        ),
      _ => null,
    };

    final userMessage = switch (event) {
      TextSubmitted(:final text) => InputMessage.user(text),
      ImageSubmitted(:final text) => InputMessage.userBlocks([
        InputContentBlock.image(
          ImageSource.base64(
            data: base64Encode(bytes!.buffer.asUint8List()),
            mediaType: ImageMediaType.png,
          ),
        ),
        if (text.isNotEmpty) InputContentBlock.text(text),
      ]),
      DocumentSubmitted(:final document, :final text) =>
        switch (document.type) {
          DocumentType.pdf => InputMessage.userBlocks([
            InputContentBlock.document(
              DocumentSource.base64Pdf(
                base64Encode(bytes!.buffer.asUint8List()),
              ),
              title: document.displayName,
              citations: const RequestCitationsConfig(),
            ),
            if (text.isNotEmpty) InputContentBlock.text(text),
          ]),
          DocumentType.csv => InputMessage.userBlocks([
            if (text.isNotEmpty) InputContentBlock.text(text),
            InputContentBlock.containerUpload(fileId: fileMetadata!.id),
          ]),
        },
    };

    final extraTools = switch (event) {
      DocumentSubmitted(:final document)
          when document.type == DocumentType.csv =>
        [
          ToolDefinition.builtIn(
            BuiltInTool.codeExecution(type: 'code_execution_20260120'),
          ),
        ],
      _ => <ToolDefinition>[],
    };

    emit(
      state.copyWith(
        status: ChatStatus.submitting,
        messages: [...state.messages, userMessage],
        extraTools: extraTools,
      ),
    );

    emit(state.copyWith(status: ChatStatus.idle, extraTools: const []));
  }
}
